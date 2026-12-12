import { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { loadMixedStudyData } from './services/mixedReviewData';
import { prelearningQueue, prelearningSeconds } from './services/prelearning';
import { formatReviewTime } from './services/reviewTimer';
import MultipleChoiceCard from './components/MultipleChoiceCard';
import type { Card } from './types';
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
  const start = () => { setQueue(questions); setIndex(0); setFinished(false); const time = Date.now(); setStartedAt(time); setNow(time); };
  const remaining = prelearningSeconds(startedAt, now);

  return <div className="knowledge-container"><main className="knowledge-content">
    <button className="back-button" onClick={() => navigate('/knowledge')}>← Back to knowledge</button>
    <h1>10-minute topic preview</h1>
    <p>Explore what you already think. It is fine to be wrong: answers reveal explanations, and this preview does not save results or change review schedules.</p>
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
      <MultipleChoiceCard key={queue[index].id} card={queue[index]} onResult={next} onSkip={next} />
      <button className="back-button" onClick={() => setFinished(true)}>Finish preview</button>
    </div>}
    {queue && finished && <div><h2>Preview finished</h2><p>Your review schedule has not changed. Bring any surprises or questions to our lesson.</p><button className="primary-btn" onClick={() => { setQueue(null); setFinished(false); }}>Choose another topic</button></div>}
  </main></div>;
}
