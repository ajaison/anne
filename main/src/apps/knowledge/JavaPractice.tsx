import { useEffect, useState } from 'react';
import { Link, useParams, useSearchParams } from 'react-router-dom';
import { ArrowLeft, ArrowRight } from 'lucide-react';
import MultipleChoiceCard from './components/MultipleChoiceCard';
import { fetchProjects } from './services/supabase';
import { loadPathwayData, setupPathwayTopics } from './services/pathways';
import { resolvePathwayTopics, summarizeTopic } from './services/pathwayProgress';
import { dailyStudyQueue } from './services/dailyStudy';
import { answerKey, readAnswers, attemptedQuestions, questionKey } from './services/javaActivity';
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
  useEffect(() => {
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
      if (!stopped) setData(loaded);
    }
    connect().catch(() => {
      if (!stopped) setNotice('Could not load scheduled reviews. Lessons are still available.');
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
  return <PracticePage key={params.toString()} data={data} waiting={waiting} notice={notice}
    retry={() => { setNotice(''); setWaiting(true); setReload(v => v+1); }} setup={setup} busy={busy} />;
}

function PracticePage({ data, waiting, notice, retry, setup, busy }: {
  data: ProjectData | null; waiting: boolean; notice: string; retry: () => void; setup: () => void; busy: boolean;
}) {
  const [params] = useSearchParams();
  const { projectId } = useParams();
  const id = projectId ?? data?.project.id;
  const home = id ? projectPath(id) : '/knowledge/java';
  const [answers, setAnswers] = useState(() => {
    try { return readAnswers(); } catch { return null; }
  });
  const [storageError, setStorageError] = useState(!answers);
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
  function record(correct: boolean) {
    try {
      const updated = { ...readAnswers(), [key(current)]: correct };
      localStorage.setItem(answerKey, JSON.stringify(updated));
      setAnswers(updated);
    }
    catch { setStorageError(true); }
    setSession(previous => [...previous, correct]);
    setPosition(previous => previous + 1);
  }
  const dueDeck = summaries.find(t => t.summary.dueQuestions)?.decks.find(d =>
    data && summarizeTopic([d], data.concepts, data.cards, data.reviews).dueQuestions);
  return <div className="knowledge-container java-practice">
    <header className="knowledge-header">
      <div className="header-top pathway-nav">
        <Link className="back-button" to={back}><ArrowLeft size={18}/>{lesson ? 'Lessons' : topic ? 'All topics' : 'Knowledge'}</Link>
        {id && !topic && <Link className="back-button" to={'/knowledge/project/' + id}>Manage decks</Link>}
        <Link className="back-button" to="/progress">Learning progress</Link>
      </div>
      <p className="pathway-eyebrow">{lesson ? topic?.title : topic ? pathway.title : data?.project.name ?? 'Knowledge'}</p>
      <h1>{lesson?.title ?? topic?.title ?? pathway.title}</h1>
      <p className="project-subtitle">{lesson?.objective ?? topic?.objective ??
        'Choose a lesson, predict the answer and check the explanation. Start with the first lesson in each topic.'}</p>
    </header>
    <main className="knowledge-content pathway-content">
      {storageError && <p role="alert">This browser could not save lesson progress.</p>}
      {lesson && <p className="pathway-note">Next Question saves your lesson answer on this device. Use Study today for scheduled reviews.</p>}
      {!lesson && waiting && <p role="status">Checking your review schedule…</p>}
      {!lesson && notice && <p role="status">{notice} <button className="back-button" onClick={retry}>Retry</button></p>}
      {!topic ? <>
        <section className="pathway-overview" aria-label="Pathway overview">
          <div><strong>{topics.length} topics</strong><span>{topics.reduce((n,t) => n + t.lessons.length, 0)} lessons</span></div>
          <div><strong>{summaries.reduce((n,t) => n+t.attempted.size, 0)} / {topics.reduce((n,t) => n+t.count, 0)}</strong><span>Lesson questions attempted</span></div>
          <div><strong>{queue ? queue.dueCount + queue.remainingDue : '—'}</strong><span>Reviews due</span></div>
        </section>
        {queue && <section className="pathway-topic">
          <h2>Scheduled practice</h2>
          <p>{queue.cards.length ? `Next session · ${queue.dueCount} due and ${queue.newCount} new` : 'No scheduled questions ready. Choose a lesson below.'}</p>
          <div className="pathway-actions">
            <Link className="study-btn" to={home + '/study'}>Study today</Link>
            <Link className="study-btn" to={home + '/study?duration=15'}>15-minute review</Link>
            {dueDeck && <Link className="back-button" to={topicUrl(dueDeck.id, pathway.id)}>Open next due topic</Link>}
          </div>
          <p>Reviews use your project cards. Lessons include the full curriculum and save answers on this device. Matching reviews count towards lesson progress once.</p>
        </section>}
        <details className="pathway-topic"><summary>How to plan a Java hour</summary>
          <p>Spend 15 minutes on due reviews, 20 on a new lesson, 20 writing a small program from memory and 5 recording what surprised you. Revisit a missed rule next week with different inputs.</p>
          <p>Keep the four-hour weekly goal flexible. Use one Java hour, two frontend hours and one hour for review or workplace practice. Add sessions in the study calendar.</p>
        </details>
        {[...new Set(topics.map(t => t.section))].map(section => <section className="pathway-section" key={section}>
          <h2>{section}</h2><div className="pathway-grid">
          {summaries.map((t,i) => t.section === section && <article key={t.id} className="pathway-topic">
            <div className="pathway-topic-heading"><span className="pathway-topic-number">{i+1}</span><h3>{t.title}</h3></div>
            <p>{t.lessons.length} lessons · {t.attempted.size} of {t.count} attempted</p>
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
            <p>{item.objective}</p><p>{done} of {item.cards.length} attempted</p>
            <Link className="pathway-open" to={url + '&start=' + (next ?? item.cards[0]).key}>
              {next ? done ? 'Resume' : 'Start lesson' : 'Practise again'} <ArrowRight size={16}/></Link>
          </article>;
        })}</div>
        <article className="pathway-topic"><h3>Try it from memory</h3><p>{topic.task}</p></article>
      </> : current ? <section className="pathway-topic java-exercise">
        <p>Question {start + position + 1} of {cards.length}</p>
        <MultipleChoiceCard key={key(current)} card={{
          id: key(current), deck_id: topic.id, concept_id: lesson.key, question: current.question,
          answer: [current.correct_option, current.explanation, '[Java reference](' + current.source + ')'].join('\n\n'),
          distractors: current.distractors, card_type: 'multiple_choice', interval: 0, repetitions: 0, ease_factor: 2.5, next_review: '',
        }} onResult={record} onSkip={() => setPosition(p => p + 1)} />
      </section> : <section className="pathway-topic" role="status">
        <h2>Lesson finished</h2><p>{session.filter(Boolean).length} of {session.length} correct this time.</p>
        <h3>Try it from memory</h3><p>{topic.task}</p>
        <Link className="pathway-open" to={topicPath}>Choose another lesson <ArrowRight size={16}/></Link>
      </section>}
    </main>
  </div>;
}
