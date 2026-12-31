import { useEffect, useState } from 'react';
import { Link, useSearchParams } from 'react-router-dom';
import { ArrowLeft, ArrowRight } from 'lucide-react';
import MultipleChoiceCard from './components/MultipleChoiceCard';
import { getPathway } from './curricula/pathways';
import foundation from '../../../cards/pathways/java_foundations_1_2.json';
import first from '../../../cards/pathways/java_types_depth_1.json';
import second from '../../../cards/pathways/java_types_depth_2.json';
import flow from '../../../cards/pathways/java_control_flow_curriculum.json';
import core from '../../../cards/pathways/java_core_3_15.json';
import methods from '../../../cards/pathways/java_methods.json';
import './KnowledgeApp.css';
import './PathwayView.css';
import './JavaPractice.css';

type Question = Pick<typeof core.topics[number]['concepts'][number]['cards'][number],
  'key' | 'question' | 'correct_option' | 'distractors' | 'explanation' | 'source'>;
type Lesson = { key: string; title: string; objective: string; cards: Question[] };
const types = new Map<string, Lesson>();
for (const pack of [foundation, first, second]) {
  for (const lesson of pack.topics[0].concepts) {
    const existing = types.get(lesson.key);
    if (existing) existing.cards.push(...lesson.cards);
    else types.set(lesson.key, { ...lesson, cards: [...lesson.cards] });
  }
}
const topics = getPathway('java-core')!.topics.map(topic => {
  const pack = topic.id === 'methods' ? methods.topics[0] : core.topics.find(item => item.key === topic.id);
  const lessons: Lesson[] = topic.id === 'types' ? [...types.values()] :
    topic.id === 'control-flow' ? flow.topics[0].concepts : pack?.concepts ?? [];
  const task = pack?.task ?? (topic.id === 'types'
    ? 'Calculate an order total in cents. Test integer division and a possible overflow.'
    : 'Write a request router with a switch and a guard for missing input.');
  return { ...topic, lessons, task, count: lessons.reduce((sum, lesson) => sum + lesson.cards.length, 0) };
});

const home = '/knowledge/java';
const storageKey = 'anne:java-practice:v1';
type Answers = Record<string, boolean>;
function readAnswers(): Answers {
  try { return JSON.parse(localStorage.getItem(storageKey) ?? '{}') ?? {}; }
  catch { return {}; }
}

export default function JavaPractice() {
  const [params] = useSearchParams();
  return <PracticePage key={params.toString()} />;
}

function PracticePage() {
  const [params] = useSearchParams();
  const [answers, setAnswers] = useState(readAnswers);
  const [storageError, setStorageError] = useState(false);
  const [position, setPosition] = useState(0);
  const [session, setSession] = useState<boolean[]>([]);
  const topic = topics.find(item => item.id === params.get('topic'));
  const lesson = topic?.lessons.find(item => item.key === params.get('lesson'));
  const topicPath = home + '?topic=' + topic?.id;
  const key = (q: Question) => topic?.id + '/' + lesson?.key + '/' + q.key;
  const cards = lesson?.cards ?? [];
  const start = Math.max(0, cards.findIndex(q => q.key === params.get('start')));
  const current = cards[start + position];
  const back = lesson ? topicPath : topic ? home : '/knowledge';
  useEffect(() => { window.scrollTo(0, 0); }, [position, params]);
  function record(correct: boolean) {
    const updated = { ...answers, [key(current)]: correct };
    setAnswers(updated);
    try { localStorage.setItem(storageKey, JSON.stringify(updated)); }
    catch { setStorageError(true); }
    setSession(previous => [...previous, correct]);
    setPosition(previous => previous + 1);
  }
  const progress = (id: string, lessons: Lesson[]) => lessons.reduce((sum, item) =>
    sum + item.cards.filter(q => typeof answers[id + '/' + item.key + '/' + q.key] === 'boolean').length, 0);
  return <div className="knowledge-container java-practice">
    <header className="knowledge-header">
      <div className="header-top pathway-nav">
        <Link className="back-button" to={back}><ArrowLeft size={18}/>{lesson ? 'Lessons' : topic ? 'All topics' : 'Knowledge'}</Link>
        <Link className="back-button" to="/progress">Study calendar</Link>
      </div>
      <p className="pathway-eyebrow">{lesson ? topic?.title : 'Java 27 · Local practice'}</p>
      <h1>{lesson?.title ?? topic?.title ?? 'Java practice'}</h1>
      <p className="project-subtitle">{lesson?.objective ?? topic?.objective ??
        'Choose a lesson, predict the answer and check the explanation. Start with the first lesson in each topic.'}</p>
    </header>
    <main className="knowledge-content pathway-content">
      {storageError ? <p role="alert">Storage unavailable. Progress will only last on this page.</p> :
        <p className="pathway-note">Next Question saves your answer in this browser. Scheduled reviews and preview scores stay separate.</p>}
      {!topic ? <>
        <section className="pathway-overview" aria-label="Practice overview">
          <div><strong>{topics.length}</strong><span>Topics</span></div>
          <div><strong>{topics.reduce((n,t) => n + t.lessons.length, 0)}</strong><span>Lessons</span></div>
          <div><strong>{topics.reduce((n,t) => n + progress(t.id,t.lessons), 0)} / {topics.reduce((n,t) => n + t.count, 0)}</strong><span>Questions attempted here</span></div>
        </section>
        <details className="pathway-topic"><summary>How to plan a Java hour</summary>
          <p>Spend 15 minutes on due reviews, 20 on a new lesson, 20 writing a small program from memory and 5 recording what surprised you. Revisit a missed rule next week with different inputs.</p>
          <p>Keep the four-hour weekly goal flexible. Use one Java hour, two frontend hours and one hour for review or workplace practice. Add sessions in the study calendar.</p>
        </details>
        {[...new Set(topics.map(t => t.section))].map(section => <section className="pathway-section" key={section}>
          <h2>{section}</h2><div className="pathway-grid">
          {topics.map((t,i) => t.section === section && <article key={t.id} className="pathway-topic">
            <div className="pathway-topic-heading"><span className="pathway-topic-number">{i+1}</span><h3>{t.title}</h3></div>
            <p>{t.lessons.length} lessons · {progress(t.id,t.lessons)} of {t.count} attempted</p>
            <Link className="pathway-open" to={home + '?topic=' + t.id}>Explore lessons <ArrowRight size={16}/></Link>
          </article>)}</div></section>)}
      </> : !lesson ? <>
        <div className="pathway-grid">{topic.lessons.map(item => {
          const url = topicPath + '&lesson=' + item.key;
          const next = item.cards.find(q => typeof answers[topic.id + '/' + item.key + '/' + q.key] !== 'boolean');
          const done = progress(topic.id,[item]);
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
