import { useEffect, useRef, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { loadMixedStudyData } from './services/mixedReviewData';
import { prelearningQueue, prelearningSeconds } from './services/prelearning';
import { formatReviewTime } from './services/reviewTimer';
import MultipleChoiceCard from './components/MultipleChoiceCard';
import type { Card } from './types';
import { summarizePreviewEvidence, type PreviewTopicSummary } from './services/previewEvidence';
import { createPreviewAttempt, loadPreviewEvidence, savePreviewAttempt } from './services/previewPersistence';
import { newReviewId } from './services/reviewSaver';
import './KnowledgeApp.css';

type StudyData = Awaited<ReturnType<typeof loadMixedStudyData>>;

export default function PrelearningSession() {
  const navigate = useNavigate();
  const [data, setData] = useState<StudyData | null>(null);
  const [error, setError] = useState('');
  const [projectId, setProjectId] = useState('');
  const [deckId, setDeckId] = useState('');
  const [conceptId, setConceptId] = useState('');
  const [queue, setQueue] = useState<Card[] | null>(null);
  const [index, setIndex] = useState(0);
  const [startedAt, setStartedAt] = useState(0);
  const [now, setNow] = useState(0);
  const [finished, setFinished] = useState(false);
  const [saving, setSaving] = useState(false);
  const savingRef = useRef(false);
  const [saveError, setSaveError] = useState('');
  const [evidence, setEvidence] = useState<PreviewTopicSummary[] | null>(null);
  const [evidenceError, setEvidenceError] = useState('');
  const sessionId = useRef('');
  const attemptIds = useRef(new Map<string, string>());

  useEffect(() => {
    let cancelled = false;
    loadMixedStudyData().then(result => { if (!cancelled) setData(result); })
      .catch(() => { if (!cancelled) setError('Could not load topics. Check your connection and try again.'); });
    return () => { cancelled = true; };
  }, []);
  useEffect(() => {
    if (!queue || finished) return;
    const timer = window.setInterval(() => setNow(Date.now()), 1000);
    return () => window.clearInterval(timer);
  }, [queue, finished]);

  const decks = data?.decks.filter(deck => deck.project_id === projectId) ?? [];
  const concepts = data?.concepts.filter(concept => concept.deck_id === deckId) ?? [];
  const questions = data && deckId ? prelearningQueue(data.cards, data.reviews, deckId, conceptId) : [];
  const next = () => { if (!queue || index + 1 >= queue.length) setFinished(true); else setIndex(index + 1); };
  const recordAndNext = async (correct: boolean, skipped = false) => {
    const card = queue?.[index];
    if (!card || savingRef.current) return;
    savingRef.current = true;
    setSaving(true);
    setSaveError('');
    try {
      let id = attemptIds.current.get(card.id);
      if (!id) {
        const attempt = createPreviewAttempt({
          session_id: sessionId.current, card_id: card.id, deck_id: card.deck_id,
          concept_id: card.concept_id ?? null, first_attempt: !skipped, correct, skipped,
        });
        id = attempt.id;
        attemptIds.current.set(card.id, id);
        pendingAttempts.current.set(card.id, attempt);
        await savePreviewAttempt(attempt);
      } else {
        // Reuse the original complete row after a failed request so retries are idempotent.
        const prior = pendingAttempts.current.get(card.id);
        if (prior) await savePreviewAttempt(prior);
      }
      next();
    } catch (err) {
      setSaveError(err instanceof Error ? err.message : 'Could not save this preview answer. Retry.');
    } finally {
      savingRef.current = false;
      setSaving(false);
    }
  };
  const pendingAttempts = useRef(new Map<string, ReturnType<typeof createPreviewAttempt>>());
  const start = () => {
    setQueue(questions); setIndex(0); setFinished(false); setEvidence(null); setEvidenceError(''); setSaveError('');
    sessionId.current = newReviewId(); attemptIds.current.clear(); pendingAttempts.current.clear();
    const time = Date.now(); setStartedAt(time); setNow(time);
  };
  const remaining = prelearningSeconds(startedAt, now);

  useEffect(() => {
    if (!finished || !queue?.length) return;
    let cancelled = false;
    loadPreviewEvidence(queue[0].deck_id).then(rows => {
      if (!cancelled) setEvidence(summarizePreviewEvidence(rows));
    }).catch(err => {
      if (!cancelled) setEvidenceError(err instanceof Error ? err.message : 'Could not load topic evidence.');
    });
    return () => { cancelled = true; };
  }, [finished, queue]);

  return <div className="knowledge-container"><main className="knowledge-content">
    <button className="back-button" onClick={() => navigate('/knowledge')}>← Back to knowledge</button>
    <h1>10-minute topic preview</h1>
    <p>Explore what you already think. It is fine to be wrong: answers reveal explanations and are saved as preview evidence. They do not change review schedules.</p>
    {error && <p role="alert">{error}</p>}
    {!data && !error && <p>Loading topics…</p>}
    {data && !queue && <div>
      <p><label>Subject <select value={projectId} onChange={event => { setProjectId(event.target.value); setDeckId(''); setConceptId(''); }}><option value="">Choose a subject</option>{data.projects.map(project => <option key={project.id} value={project.id}>{project.name}</option>)}</select></label></p>
      {projectId && <p><label>Topic <select value={deckId} onChange={event => { setDeckId(event.target.value); setConceptId(''); }}><option value="">Choose a topic</option>{decks.map(deck => <option key={deck.id} value={deck.id}>{deck.name}</option>)}</select></label></p>}
      {deckId && concepts.length > 0 && <p><label>Focus <select value={conceptId} onChange={event => setConceptId(event.target.value)}><option value="">All questions in topic</option>{concepts.map(concept => <option key={concept.id} value={concept.id}>{concept.title}</option>)}</select></label></p>}
      {deckId && <p>{questions.length ? `${questions.length} prepared questions available (up to 20). You may finish early.` : 'No prepared multiple-choice questions for this selection yet.'}</p>}
      <button className="primary-btn" disabled={!questions.length} onClick={start}>Start preview</button>
    </div>}
    {queue && !finished && <div>
      <p role="timer">{remaining ? `${formatReviewTime(remaining)} remaining` : '10 minutes complete — continue or finish when ready.'}</p>
      <p>Question {index + 1} of {queue.length}</p>
      <MultipleChoiceCard key={queue[index].id} card={queue[index]} onResult={correct => { void recordAndNext(correct); }} onSkip={() => { void recordAndNext(false, true); }} disabled={saving} />
      {saveError && <p role="alert">{saveError}</p>}
      <button className="back-button" disabled={saving} onClick={() => setFinished(true)}>Finish preview</button>
    </div>}
    {queue && finished && <div><h2>Preview finished</h2><p>Your review schedule has not changed. Bring any surprises or questions to our lesson.</p>
      {!evidence && !evidenceError && <p>Loading saved topic evidence…</p>}
      {evidenceError && <p role="alert">Saved answers are safe, but the topic summary could not be loaded: {evidenceError}</p>}
      {evidence && <section aria-label="Saved preview evidence"><h3>Topic evidence</h3>{evidence.length ? <ul>{evidence.map(topic => {
        const title = topic.conceptId ? concepts.find(concept => concept.id === topic.conceptId)?.title ?? 'Other concept' : 'Unmapped cards';
        return <li key={topic.conceptId ?? 'unmapped'}>{title}: {topic.correct}/{topic.attempts} correct across {topic.sessions} preview session{topic.sessions === 1 ? '' : 's'}{topic.skipped ? `; ${topic.skipped} skipped` : ''}</li>;
      })}</ul> : <p>No answers were saved in this topic yet.</p>}</section>}
      <button className="primary-btn" onClick={() => { setQueue(null); setFinished(false); setEvidence(null); }}>Choose another topic</button></div>}
  </main></div>;
}
