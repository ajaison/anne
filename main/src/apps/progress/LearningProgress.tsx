import { Link } from 'react-router-dom';
import data from './summary.json';

const topics = data.groups.flatMap(group => group.topics);
const covered = topics.filter(topic => topic.coverage === 'covered').length;
const applied = topics.filter(topic => topic.independent).length;
const percentage = (count: number) => topics.length ? Math.round(100 * count / topics.length) : 0;
const labels: Record<string, string> = { covered: 'Covered', started: 'In progress', not_started: 'Upcoming' };

export default function LearningProgress() {
  return <main className="anne-home"><div className="anne-shell">
    <Link to="/">← All apps</Link>
    <h1>Learning progress</h1>
    <p>Updated <time dateTime={data.updated}>{data.updated}</time></p>
    <div className="anne-grid">
      <section className="anne-panel"><h2>Your next five minutes</h2>
        <strong>{data.next.track} · {data.next.skill}</strong><p>{data.next.action}</p>
      </section>
      <section className="anne-panel"><h2>Your goal</h2><p>{data.goal}</p></section>
      <section className="anne-panel"><h2>Roadmap progress</h2>
        <p>{covered} of {topics.length} topics covered ({percentage(covered)}%)</p>
        <p>{applied} independently applied ({percentage(applied)}%)</p>
        <p>Retention · {data.retention}</p><p>Exam readiness · {data.certification}</p>
      </section>
      <section className="anne-panel"><h2>Recent sessions</h2>
        {data.sessions.map(session => <p key={session.date}><time>{session.date}</time><br />{session.summary}</p>)}
      </section>
      <section className="anne-panel"><h2>Habits</h2>
        {data.habits.map(habit => <p key={habit.name}><strong>{habit.name}</strong><br />{habit.status}</p>)}
      </section>
      <section className="anne-panel"><h2>Topics</h2>
        {data.groups.map(group => <details key={group.track + group.title}><summary>{group.track} · {group.title}</summary>
          <ul>{group.topics.map(topic => <li key={topic.name}>{topic.name} · {labels[topic.coverage]}{topic.independent && ' · Applied independently'}</li>)}</ul>
        </details>)}
      </section>
    </div>
  </div></main>;
}
