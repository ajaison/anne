import { useEffect, useRef, useState } from 'react';
import { Link, useParams, useSearchParams } from 'react-router-dom';
import { ArrowLeft, ArrowRight } from 'lucide-react';
import MultipleChoiceCard from './components/MultipleChoiceCard';
import { fetchProjects } from './services/supabase';
import { loadPathwayData, setupPathwayTopics } from './services/pathways';
import { resolvePathwayTopics, summarizeTopic } from './services/pathwayProgress';
import { dailyStudyQueue } from './services/dailyStudy';
import { newReviewId } from './services/reviewSaver';
import { saveChoice, lessonIntent, type LessonIntent, type SavedChoice } from './services/choiceReview';
import { sendChoice } from './services/choicePersistence';
import { db } from './services/db';
import { readAnswers, attemptedQuestions, questionKey } from './services/javaActivity';
import { getPathway, pathwayForProject, topicUrl } from './curricula/pathways';
import { topics, type Question } from './javaLibrary';
import './KnowledgeApp.css';
import './PathwayView.css';
import './JavaPractice.css';

const pathway = getPathway('java-core')!;
type ProjectData = Awaited<ReturnType<typeof loadPathwayData>>;
const projectPath = (id: string) => '/knowledge/project/' + id + '/pathway/java-core';

export default function JavaPractice() {
  const { projectId } = useParams();
  return <JavaProject key={projectId ?? "auto"} />;
}

function JavaProject() {
  const [params] = useSearchParams();
  const { projectId } = useParams();
  const [data, setData] = useState<ProjectData | null>(null);
  const [notice, setNotice] = useState('');
  const [reload, setReload] = useState(0);
  const [waiting, setWaiting] = useState(true);
  const [busy, setBusy] = useState(false);
  const revision = useRef(0);
  useEffect(() => {
    const refresh = () => { if (!document.hidden) setReload(v => v + 1); };
    window.addEventListener('focus', refresh);
    window.addEventListener('online', refresh);
    document.addEventListener('visibilitychange', refresh);
    return () => {
      window.removeEventListener('focus', refresh);
      window.removeEventListener('online', refresh);
      document.removeEventListener('visibilitychange', refresh);
    };
  }, []);
  useEffect(() => {
    const version = revision.current;
    let stopped = false;
    async function connect() {
      let id = projectId;
      if (!id) {
        const result = await fetchProjects();
        if (result.error) throw result.error;
        const matches = (result.data ?? []).filter(p => pathwayForProject(p.name)?.id === pathway.id);
        if (stopped) return;
        if (matches.length !== 1) {
          setNotice(matches.length ? 'Choose a Java project in Knowledge to see its reviews.' : 'Create a Java project in Knowledge to add scheduled reviews.');
          return;
        }
        id = matches[0].id;
      }
      if (!id) return;
      const loaded = await loadPathwayData(id);
      if (pathwayForProject(loaded.project.name)?.id !== pathway.id) throw new Error();
      if (!stopped && revision.current === version) {
        setData(loaded);
        setNotice('');
      }
    }
    connect().catch(() => {
      if (!stopped) setNotice('Could not refresh the Java project. Reconnect and retry.');
    }).finally(() => { if (!stopped) setWaiting(false); });
    return () => { stopped = true; };
  }, [projectId, reload]);
  async function setup() {
    if (!data || busy) return;
    setBusy(true);
    try {
      const decks = await setupPathwayTopics(data.project.id, pathway);
      setData({ ...data, decks });
    } catch { setNotice('Could not set up the remaining decks. Please retry.'); }
    finally { setBusy(false); }
  }
  function merge(saved: SavedChoice) {
    revision.current++;
    const put = <T extends {id: string}>(rows: T[], row: T) =>
      [...rows.filter(item => item.id !== row.id), row];
    setData(prev => prev && prev.project.id === saved.deck.project_id ? {
      ...prev, decks: put(prev.decks,saved.deck), concepts: put(prev.concepts,saved.concept),
      cards: put(prev.cards,saved.card), reviews: put(prev.reviews,saved.review),
    } : prev);
    void db.cards.put(saved.card).catch(() => { /* Online history is authoritative. */ });
  }
  return <PracticePage key={(data?.project.id ?? '') + params.toString()} merge={merge} data={data} waiting={waiting} notice={notice}
    retry={() => { setNotice(''); setWaiting(true); setReload(v => v+1); }} setup={setup} busy={busy} />;
}

function PracticePage({ data, waiting, notice, retry, setup, busy, merge }: {
  merge: (saved: SavedChoice) => void;
  data: ProjectData | null; waiting: boolean; notice: string; retry: () => void; setup: () => void; busy: boolean;
}) {
  const [params] = useSearchParams();
  const { projectId } = useParams();
  const id = projectId ?? data?.project.id;
  const home = id ? projectPath(id) : '/knowledge/java';
  const [answers] = useState(() => {
    try { return readAnswers(); } catch { return null; }
  });
  const pendingKey = 'anne:java-review:' + id;
  const [pending, setPending] = useState<LessonIntent | null>(() => {
    try {
      const draft = JSON.parse(sessionStorage.getItem(pendingKey) ?? 'null');
      return id && draft?.project === id && draft.question?.key && draft.lesson?.key && draft.topic?.id
        && draft.id && typeof draft.correct === 'boolean' ? draft : null;
    } catch { return null; }
  });
  const [restoring, setRestoring] = useState(!!pending);
  const [restored, setRestored] = useState<boolean>();
  const lock = useRef(false);
  const [saving, setSaving] = useState(false);
  const [failure, setFailure] = useState('');
  const [savedDate, setSavedDate] = useState('');
  const queue = data && dailyStudyQueue(pathway, data.project.id, data.decks, data.concepts, data.cards, data.reviews);
  const matched = resolvePathwayTopics(pathway, data?.decks ?? [], id ?? '');
  const included = new Set(matched.flatMap(t => t.decks.map(d => d.id)));
  const otherDecks = data?.decks.filter(d => !included.has(d.id)) ?? [];
  const reviewed = new Set(data?.reviews.map(row => row.exercise_id ?? row.card_id));
  const summaries = topics.map((t,i) => {
    const decks = matched[i].decks;
    const cards = data?.cards.filter(card => decks.some(d => d.id === card.deck_id)) ?? [];
    const summary = summarizeTopic(decks, data?.concepts ?? [], cards, data?.reviews ?? []);
    const attempted = attemptedQuestions(t.id, t.lessons, answers ?? {}, cards.filter(c => reviewed.has(c.id)));
    return { ...t, decks, attempted, summary };
  });
  const [position, setPosition] = useState(0);
  const [session, setSession] = useState<boolean[]>([]);
  const topic = summaries.find(item => item.id === params.get('topic'));
  const lesson = topic?.lessons.find(item => item.key === params.get('lesson'));
  const topicPath = home + '?topic=' + topic?.id;
  const key = (q: Question) => topic?.id + '/' + lesson?.key + '/' + q.key;
  const cards = lesson?.cards ?? [];
  const start = Math.max(0, cards.findIndex(q => q.key === params.get('start')));
  const current = cards[start + position];
  const back = lesson ? topicPath : topic ? home : '/knowledge';
  useEffect(() => { window.scrollTo(0, 0); }, [position, params]);
  async function submit(draft: LessonIntent, restoring = false) {
    if (lock.current || !data || draft.project !== data.project.id) return;
    lock.current = true;
    setSaving(true);
    setPending(draft);
    setFailure('');
    try {
      sessionStorage.setItem(pendingKey, JSON.stringify(draft));
      const known = data.cards.find(card => card.question === draft.question.question &&
        matched.find(t => t.id === draft.topic.id)?.decks.some(d => d.id === card.deck_id));
      const saved = await saveChoice(sendChoice, draft, known);
      merge(saved);
      sessionStorage.removeItem(pendingKey);
      setPending(null);
      setRestoring(false);
      if (current && key(current) === questionKey(draft.topic.id,draft.lesson.key,draft.question.key)) {
        if (restoring) setRestored(draft.correct);
        setSavedDate(new Date(saved.card.next_review).toLocaleString());
      }
    } catch (error) {
      setFailure(error instanceof Error ? error.message : 'Reconnect and try again.');
    } finally {
      lock.current = false;
      setSaving(false);
    }
  }
  function record(correct: boolean) {
    setRestored(undefined);
    setSavedDate('');
    setSession(previous => [...previous, correct]);
    setPosition(previous => previous + 1);
  }
  const dueDeck = summaries.find(t => t.summary.dueQuestions)?.decks.find(d =>
    data && summarizeTopic([d], data.concepts, data.cards, data.reviews).dueQuestions);
  return <div className={`knowledge-container java-practice${lesson ? ' lesson-page' : ''}`}>
    <header className="knowledge-header">
      <div className="header-top pathway-nav">
        <Link className="back-button" to={back}><ArrowLeft size={18}/>{lesson ? 'Lessons' : topic ? 'All topics' : 'Knowledge'}</Link>
        {id && !topic && <Link className="back-button" to={'/knowledge/project/' + id}>Manage decks</Link>}
      </div>
      <p className="pathway-eyebrow">{lesson ? topic?.title : topic ? pathway.title : data?.project.name ?? 'Knowledge'}</p>
      <h1>{lesson?.title ?? topic?.title ?? pathway.title}</h1>
      <p className="project-subtitle">{lesson?.objective ?? topic?.objective ??
        'Choose a lesson, predict the answer and check the explanation. Start with the first lesson in each topic.'}</p>
    </header>
    <main className="knowledge-content pathway-content">
      {!answers && <p role="alert">Earlier browser-only attempts are unavailable.</p>}
      {waiting && <p role="status">Checking your review schedule…</p>}
      {notice && <p role="status">{notice} <button className="back-button" onClick={retry}>Retry</button></p>}
      {saving && <p role="status">Saving answer and scheduling review…</p>}
      {pending && !saving && <div className="study-save-notice" role="alert">
        <p>Unconfirmed answer in {pending.lesson.title}. {failure}</p>
        <button className="back-button" disabled={!data} onClick={() => submit(pending, restoring)}>Retry saving answer</button>
        <button className="back-button" onClick={() => {
          if (!window.confirm('Discard this pending answer? This cannot undo a review already saved online.')) return;
          sessionStorage.removeItem(pendingKey);
          window.location.reload();
        }}>Discard pending answer</button>
      </div>}
      {!topic ? <>
        <section className="pathway-overview" aria-label="Pathway overview">
          <div><strong>{topics.length} topics</strong><span>{topics.reduce((n,t) => n + t.lessons.length, 0)} lessons</span></div>
          <div><strong>{summaries.reduce((n,t) => n+t.attempted.size, 0)} / {topics.reduce((n,t) => n+t.count, 0)}</strong><span>Lesson questions attempted</span></div>
          <div><strong>{queue ? queue.dueCount + queue.remainingDue : '—'}</strong><span>Reviews due</span></div>
        </section>
        {queue && <section className="pathway-topic schedule-panel">
          <h2>Scheduled practice</h2>
          <p>{queue.cards.length ? `Next session · ${queue.dueCount} due and ${queue.newCount} new` : 'No scheduled questions ready. Choose a lesson below.'}</p>
          <div className="pathway-actions">
            <Link className="study-btn" to={home + '/study'}>Study today</Link>
            <Link className="study-btn" to={home + '/study?duration=15'}>15-minute review</Link>
            {dueDeck && <Link className="back-button" to={topicUrl(dueDeck.id, pathway.id)}>Open next due topic</Link>}
          </div>

        </section>}
        <details className="pathway-topic"><summary>How to plan a Java hour</summary>
          <p>Lessons and Study today share a review schedule. Coverage counts each question once, including earlier attempts on this device.</p>
          <p>Spend 15 minutes on due reviews, 20 on a new lesson, 20 writing a small program from memory and 5 recording what surprised you. Revisit a missed rule next week with different inputs.</p>
          <p>Keep the four-hour weekly goal flexible. Use one Java hour, two frontend hours and one hour for review or workplace practice. Add sessions in the study calendar.</p>
        </details>
        {[...new Set(topics.map(t => t.section))].map(section => <section className="pathway-section" key={section}>
          <h2>{section}</h2><div className="pathway-grid">
          {summaries.map((t,i) => t.section === section && <article key={t.id} className="pathway-topic">
            <div className="pathway-topic-heading"><span className="pathway-topic-number">{i+1}</span><h3>{t.title}</h3></div>
            <p>{t.lessons.length} lessons · {t.attempted.size} of {t.count} attempted</p>
            <progress aria-label={t.title + ' questions attempted'} value={t.attempted.size} max={t.count} />
            {!!t.decks.length && <p>{t.summary.dueQuestions} due · {t.summary.practisedConcepts} of {t.summary.concepts} deck concepts practised{t.summary.lastPractised && ' · Last reviewed ' + new Date(t.summary.lastPractised).toLocaleDateString()}</p>}
            <Link className="pathway-open" to={home + '?topic=' + t.id}>Explore lessons <ArrowRight size={16}/></Link>
          </article>)}</div></section>)}
        {data && matched.some(t => !t.decks.length) && <button disabled={busy} className="back-button" onClick={setup}>Set up remaining review decks</button>}
        {!!otherDecks.length && <section className="pathway-section"><h2>Other decks</h2>{otherDecks.map(d =>
          <Link className="pathway-open" key={d.id} to={topicUrl(d.id,pathway.id)}>{d.name}</Link>)}</section>}
      </> : !lesson ? <>
        {!!topic.decks.length && <section className="pathway-actions">
          {topic.decks.map(d => <Link key={d.id} className="back-button" to={topicUrl(d.id,pathway.id)}>Review deck · {d.name}</Link>)}
          <span>{topic.summary.readyQuestions} ready · {topic.summary.dueQuestions} due</span>
        </section>}
        <div className="pathway-grid">{topic.lessons.map(item => {
          const url = topicPath + '&lesson=' + item.key;
          const remaining = item.cards.filter(q => !topic.attempted.has(questionKey(topic.id,item.key,q.key)));
          const next = remaining[0];
          const done = item.cards.length - remaining.length;
          return <article className="pathway-topic" key={item.key}><h3>{item.title}</h3>
            <p>{item.objective}</p>
            <div className="lesson-coverage">{done} of {item.cards.length} attempted
              <progress aria-label={item.title + ' questions attempted'} value={done} max={item.cards.length}/>
            </div>
            <Link className="pathway-open" to={url + '&start=' + (next ?? item.cards[0]).key}>
              {next ? done ? 'Resume' : 'Start lesson' : 'Practise again'} <ArrowRight size={16}/></Link>
          </article>;
        })}</div>
        <article className="pathway-topic"><h3>Try it from memory</h3><p>{topic.task}</p></article>
      </> : current ? <section className="pathway-topic java-exercise">
        <div className="lesson-status">Question {start + position + 1} of {cards.length}
          <progress aria-label="Lesson position" value={start + position + 1} max={cards.length}/>
        </div>
        <p className="pathway-note" role="status">{savedDate ? 'Saved · Next review ' + savedDate :
          data && !pending ? 'Choosing an answer saves it to your Java project.' : ''}</p>
        {restored !== undefined ? <button className="primary-btn" onClick={() => record(restored)}>
          Continue lesson
        </button> : <MultipleChoiceCard key={key(current)} card={{
          id: key(current), deck_id: topic.id, concept_id: lesson.key, question: current.question,
          answer: [current.correct_option, current.explanation, '[Java reference](' + current.source + ')'].join('\n\n'),
          distractors: current.distractors, card_type: 'multiple_choice', interval: 0, repetitions: 0, ease_factor: 2.5, next_review: '',
        }} disabled={!data || saving || !!pending}
          onAnswer={correct => {
            if (!data || pending || savedDate) return;
            void submit(lessonIntent(data.project.id, topic, lesson, current,
              { id: newReviewId(), correct, created_at: new Date().toISOString() }));
          }}
          onResult={record} onSkip={() => setPosition(p => p + 1)} />}
      </section> : <section className="pathway-topic" role="status">
        <h2>Lesson finished</h2><p>{session.filter(Boolean).length} of {session.length} correct this time.</p>
        <h3>Try it from memory</h3><p>{topic.task}</p>
        <Link className="pathway-open" to={topicPath}>Choose another lesson <ArrowRight size={16}/></Link>
      </section>}
    </main>
  </div>;
}
