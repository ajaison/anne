import { useState } from 'react';
import { Link } from 'react-router-dom';
import data from './summary.json';
import StudyPlanner from './StudyPlanner';
import './journal.css';

const topics = data.groups.flatMap(group => group.topics);
const tracks = [...new Set(data.groups.map(group => group.track))];
const labels: Record<string, string> = {covered: 'Covered', started: 'In progress', not_started: 'Not started'};
const statuses = Object.keys(labels);
const counts = statuses.map(status => topics.filter(topic => topic.coverage === status).length);
const applied = topics.filter(topic => topic.independent).length;
const share = (n: number) => topics.length ? n * 100 / topics.length : 0;
const percent = (n: number) => share(n) > 0 && share(n) < 1 ? '<1%' : Math.round(share(n)) + '%';
const colors = ['#356b52', '#d7a24f', '#e1e9e1'];

function ProgressChart() {
  const gradient = `conic-gradient(${colors[0]} 0 ${share(counts[0])}%, ${colors[1]} 0 ${share(counts[0]+counts[1])}%, ${colors[2]} 0)`;
  return <figure className="journal-chart panel"><figcaption><h2>Topic coverage</h2></figcaption>
    <div className="chart-body"><div className="ring" style={{background:gradient}} aria-hidden="true"><strong>{topics.length}<small>topics</small></strong></div>
    <ul className="chart-key">{statuses.map((status,i) => <li key={status}><span className="swatch" style={{background:colors[i]}}/>{labels[status]} · <strong>{counts[i]}</strong> ({percent(counts[i])})</li>)}</ul></div></figure>;
}

type Topic = { name: string; coverage: string; independent: boolean; note?: string; url?: string };
function Roadmap() {
  const [term, search] = useState(''), [track, selectTrack] = useState(''), [status, selectStatus] = useState('');
  const query = term.trim().toLowerCase();
  const groups = data.groups.filter(g => !track || track === g.track).map(group => ({
    group, matches: group.topics.filter(t => (!status || status === t.coverage) && [group.track,group.title,t.name].join(' ').toLowerCase().includes(query))
  })).filter(g => g.matches.length);
  return <section id="roadmap" className="roadmap panel"><h2>Learning roadmap</h2>
    <div className="filters"><label><input type="search" aria-label="Search topics" placeholder="Search topics…" value={term} onChange={e=>search(e.target.value)}/></label>
    <label><select aria-label="Track" value={track} onChange={e=>selectTrack(e.target.value)}><option value="">All tracks</option>{tracks.map(t=><option key={t}>{t}</option>)}</select></label>
    <label><select aria-label="Progress" value={status} onChange={e=>selectStatus(e.target.value)}><option value="">All progress</option>{statuses.map(s=><option key={s} value={s}>{labels[s]}</option>)}</select></label></div>
    <p className="roadmap-summary" aria-live="polite">Showing {groups.reduce((n,g)=>n+g.matches.length,0)} topics across {groups.length} groups</p>
    {groups.length === 0 && <p>No topics match these filters.</p>}
    {groups.map(({group, matches})=><details className="topic-group" key={group.track+group.title} open={Boolean(query || status || matches.some(t=>t.coverage!=='not_started'))}>
      <summary><span className="group-title">{group.title}<small>{group.track}</small></span><span className="group-count">{group.topics.filter(t=>t.coverage==='covered').length} / {group.topics.length} covered</span></summary>
      <div className="topic-list">{matches.map((t: Topic)=><div key={t.name} className="topic"><span className="topic-name">{t.name}
        {t.url?.startsWith('https://github.com/google/guice/wiki/') && <a className="guide-link" href={t.url}>Official guide ↗</a>}
        {t.note && <small className="topic-note">{t.note}</small>}</span><span className={'topic-status '+t.coverage}>{labels[t.coverage]}{t.independent && ' · Applied independently'}</span></div>)}</div></details>)}</section>;
}

export default function LearningProgress() {
  return <div className="learning-journal"><header className="topbar"><div className="topbar-inner">
    <a className="brand" href="#overview"><span className="brand-mark">L.</span>Learning journal</a>
    <nav aria-label="Journal sections"><a href="#overview">Overview</a><a href="#study-plan">Study plan</a><a href="#roadmap">Roadmap</a><a href="#habits">Habits</a></nav>
    <Link className="all-apps" to="/">← All apps</Link></div></header>
    <main className="page"><div className="intro" id="overview"><h1>Learning progress</h1><div className="updated">Updated {data.updated}<button onClick={()=>window.location.reload()}>Refresh</button></div></div>
    <div className="hero-grid"><section className="goal-card panel"><h2>The goal</h2><p className="goal-text">{data.goal}</p><div className="tags">{tracks.map(t=><span key={t}>{t}</span>)}</div></section>
    <section className="next-card"><div className="section-kicker">NEXT SESSION · {data.next.track}</div><h2>{data.next.skill}</h2><p>{data.next.action}</p>
    <div className="next-meta">FIRST FIVE MINUTES <code>{data.next.file}</code></div><details><summary>Prepared task</summary><p>{data.next.refresher}</p><code>{data.next.command}</code></details></section></div>
    <section className="progress-section"><h2>Your progress</h2><div className="metrics">
    {([['Topic coverage',counts[0]],['Independent application',applied]] as const).map(([name,n])=><article className="metric panel" key={name}><div className="metric-label">{name}</div><div className="metric-value">{percent(n)}</div><p>{n} of {topics.length} topics</p><div className="bar"><span style={{width:share(n)+'%'}}/></div></article>)}
    {[['Retention',data.retention],['Exam readiness',data.certification]] .map(([label,metric])=>typeof metric === 'object' && <article className="metric panel" key={String(label)}><div className="metric-label">{String(label)}</div><div className="metric-word">{metric.status}</div><p>{metric.detail}</p></article>)}</div>
    <p className="measurement-note">Each checklist topic has equal weight. Independent application, delayed recall and exam readiness each require their own evidence.</p><ProgressChart/></section>
    <StudyPlanner/>
    <div className="content-grid"><Roadmap/><aside className="sidebar"><section id="habits" className="habits panel"><h2>Habits to keep</h2>{data.habits.map(h=><div className="habit" key={h.name}><div className="habit-content"><strong>{h.name}</strong><p>{h.detail}</p><small>{h.status}</small></div></div>)}</section>
    <section className="habits panel"><h2>Recent sessions</h2>{data.sessions.map(s=><div className="habit" key={s.date}><div className="habit-content"><strong>{s.date}</strong><p>{s.summary}</p></div></div>)}</section></aside></div></main></div>;
}
