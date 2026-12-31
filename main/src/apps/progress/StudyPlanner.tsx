import { useEffect, useState, type FormEvent } from 'react';
import data from './summary.json';

import { firstMonday, januarySessions, loadPlan, savePlan, type StudySession } from './januaryPlan';

const tracks = ['React / TypeScript', 'Java', 'Flexible review', 'Workplace stack'];
const weekdayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

function dateKey(date: Date) {
  return `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, '0')}-${String(date.getDate()).padStart(2, '0')}`;
}

function initialPlan() {
  try { return { sessions: loadPlan(localStorage), readable: true }; }
  catch { return { sessions: januarySessions, readable: false }; }
}

function mondayOf(date: Date) {
  const monday = new Date(date.getFullYear(), date.getMonth(), date.getDate());
  monday.setDate(monday.getDate() - ((monday.getDay() + 6) % 7));
  return monday;
}

function prettyDate(key: string, options: Intl.DateTimeFormatOptions = { weekday: 'long', day: 'numeric', month: 'short' }) {
  const [year, month, day] = key.split('-').map(Number);
  return new Date(year, month - 1, day).toLocaleDateString('en-GB', options);
}

function createId() {
  return globalThis.crypto?.randomUUID?.() ?? `${Date.now()}-${Math.random().toString(36).slice(2)}`;
}

function defaultTopic(track: string) {
  if (track === 'React / TypeScript') return data.next.skill;
  if (track === 'Java') return 'Methods and scope';
  if (track === 'Workplace stack') return 'IDP to TeamCity automation flow';
  return 'Anne review or revisit a difficult topic';
}

export default function StudyPlanner() {
  const [initial] = useState(initialPlan);
  const [sessions, setSessions] = useState(initial.sessions);
  const today = new Date();
  const todayKey = dateKey(today);
  const [selectedDate, setSelectedDate] = useState(todayKey < firstMonday ? firstMonday : todayKey);
  const [formOpen, setFormOpen] = useState(false);
  const [editingId, setEditingId] = useState<string | null>(null);
  const [date, setDate] = useState(dateKey(new Date()));
  const [time, setTime] = useState('');
  const [track, setTrack] = useState(tracks[0]);
  const [topic, setTopic] = useState(defaultTopic(tracks[0]));
  const [storageError, setStorageError] = useState(false);

  function updatePlan(next: StudySession[]) {
    setSessions(next);
    try {
      if (!initial.readable) return;
      savePlan(localStorage, next);
      setStorageError(false);
    } catch {
      setStorageError(true);
    }
  }

  const selected = new Date(selectedDate + 'T12:00:00');
  const weekStart = mondayOf(selected);
  function choose(day: string) {
    setSelectedDate(day);
    setFormOpen(false);
  }
  function shift(days: number) {
    const target = new Date(selected);
    target.setDate(target.getDate() + days);
    choose(dateKey(target));
  }
  const weekEnd = new Date(weekStart);
  weekEnd.setDate(weekStart.getDate() + 6);
  const weekStartKey = dateKey(weekStart);
  const weekEndKey = dateKey(weekEnd);
  const monthStart = new Date(selected.getFullYear(), selected.getMonth(), 1);
  const monthLength = new Date(selected.getFullYear(), selected.getMonth() + 1, 0).getDate();
  const leadingDays = (monthStart.getDay() + 6) % 7;
  const goalMinutes = data.weeklyStudyGoalMinutes ?? 240;
  const thisWeek = sessions.filter(item => item.date >= weekStartKey && item.date <= weekEndKey)
    .sort((a, b) => a.date.localeCompare(b.date) || a.time.localeCompare(b.time));
  const completedMinutes = thisWeek.reduce((sum, item) => sum + (item.minutes ?? 0), 0);
  const plannedMinutes = thisWeek.filter(item => item.minutes === null).length * 60;
  const selectedSessions = sessions.filter(item => item.date === selectedDate).sort((a, b) => a.time.localeCompare(b.time));
  const calendarDays = Array.from({ length: leadingDays + monthLength }, (_, index) =>
    index < leadingDays ? null : dateKey(new Date(selected.getFullYear(), selected.getMonth(), index - leadingDays + 1)));

  function openNewSession() {
    const chosenDate = selectedDate;
    setEditingId(null); setDate(chosenDate); setTime(''); setTrack(tracks[0]); setTopic(defaultTopic(tracks[0])); setFormOpen(true);
  }

  function openEdit(session: StudySession) {
    setEditingId(session.id); setDate(session.date); setTime(session.time); setTrack(session.track); setTopic(session.topic); setFormOpen(true);
  }

  function saveSession(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!topic.trim() || date < weekStartKey || date > weekEndKey) return;
    const item: StudySession = { id: editingId ?? createId(), date, time, track, topic: topic.trim(), minutes: editingId ? sessions.find(value => value.id === editingId)?.minutes ?? null : null };
    updatePlan(editingId ? sessions.map(value => value.id === editingId ? item : value) : [...sessions, item]);
    setSelectedDate(date); setFormOpen(false); setEditingId(null);
  }

  function logTime(event: FormEvent<HTMLFormElement>, sessionId: string) {
    event.preventDefault();
    const minutes = Number(new FormData(event.currentTarget).get('minutes'));
    if (!Number.isInteger(minutes) || minutes < 1 || minutes > 240) return;
    updatePlan(sessions.map(item => item.id === sessionId ? { ...item, minutes } : item));
  }

  function removeSession(sessionId: string) {
    updatePlan(sessions.filter(item => item.id !== sessionId));
  }

  useEffect(() => {
    if (window.location.hash === '#study-plan') document.getElementById('study-plan')?.scrollIntoView();
  }, []);

  return <section className="study-planner panel" id="study-plan" aria-labelledby="study-plan-title">
    <div className="planner-heading"><div><p className="planner-kicker">FOUR HOURS A WEEK</p><h2 id="study-plan-title">Study calendar</h2>
      <p>Choose a week to plan your sessions. Log actual minutes after studying.</p></div>
      <button className="planner-add" onClick={openNewSession}>＋ Plan a session</button></div>

    <nav className="planner-weeks" aria-label="Study weeks">
      <button className="planner-text-button" onClick={() => shift(-7)}>← Previous week</button>
      <button className="planner-text-button" onClick={() => choose(todayKey)}>Today</button>
      <button className="planner-text-button" onClick={() => choose(firstMonday)}>11 Jan 2027</button>
      <button className="planner-text-button" onClick={() => shift(7)}>Next week →</button>
    </nav>
    <div className="planner-progress">
      <div><span>Time logged</span><strong>{Math.floor(completedMinutes / 60)}h {completedMinutes % 60}m <small>of {goalMinutes / 60}h</small></strong></div>
      <div><span>Scheduled</span><strong>{thisWeek.length} sessions <small>· {Math.floor(plannedMinutes / 60)}h planned</small></strong></div>
      <div className="planner-progress-bar" role="progressbar" aria-label="Study time logged in selected week" aria-valuemin={0} aria-valuemax={goalMinutes} aria-valuenow={Math.min(completedMinutes, goalMinutes)}><span style={{ width: `${Math.min(100, completedMinutes / goalMinutes * 100)}%` }}/></div>
      <p>Aim for two frontend hours, one Java hour and one flexible review or work hour. Log actual minutes after each session.</p>
    </div>

    <div className="planner-calendar-head"><h3>{selected.toLocaleDateString('en-GB', { month: 'long', year: 'numeric' })}</h3><span>Week of {prettyDate(weekStartKey, { day: 'numeric', month: 'short' })}–{prettyDate(weekEndKey, { day: 'numeric', month: 'short' })}</span></div>
    <div className="planner-weekdays" aria-hidden="true">{weekdayNames.map(name => <span key={name}>{name}</span>)}</div>
    <div className="planner-calendar-grid" role="group" aria-label="Study month calendar">
      {calendarDays.map((day, index) => {
        if (!day) return <span className="planner-day empty" key={`empty-${index}`} aria-hidden="true"/>;
        const daySessions = sessions.filter(item => item.date === day);
        const inWeek = day >= weekStartKey && day <= weekEndKey;
        const selected = selectedDate === day;
        const isToday = dateKey(today) === day;
        return <button key={day} className={`planner-day${inWeek ? ' current-week' : ''}${selected ? ' selected' : ''}${isToday ? ' today' : ''}`} onClick={() => choose(day)} aria-label={`${prettyDate(day)}, ${daySessions.length} planned session${daySessions.length === 1 ? '' : 's'}${inWeek ? ', selected week' : ''}`} aria-pressed={selected}>
          <span className="day-number">{Number(day.slice(-2))}{isToday && <small>Today</small>}</span>
          {daySessions.length > 0 && <span className="day-markers" aria-hidden="true">{daySessions.slice(0, 3).map(item => <i key={item.id} className={item.minutes !== null ? 'done' : ''}/>)}{daySessions.length > 3 && <small>+{daySessions.length - 3}</small>}</span>}
        </button>;
      })}
    </div>
    <p className="planner-device-note">Amber dots show plans and green dots show logged time. Changes stay in this browser.</p>

    {thisWeek.length > 0 && <div className="planner-agenda">{thisWeek.map(item =>
      <button key={item.id} aria-pressed={item.date === selectedDate} onClick={() => choose(item.date)}>
        <span>{prettyDate(item.date, { weekday: 'short', day: 'numeric' })} · {item.time}</span>
        <strong>{item.track}</strong>{item.topic}
      </button>)}</div>}
    <div className="planner-day-heading"><div><p className="planner-kicker">SELECTED DAY</p><h3>{prettyDate(selectedDate)}</h3></div>
      <button className="planner-text-button" onClick={openNewSession}>＋ Add session</button></div>
    {selectedSessions.length ? <div className="planner-session-list">{selectedSessions.map(session => <article className="planner-session" key={session.id}>
      <div className="session-time">{session.time}<small>{session.minutes === null ? 'Planned' : `${session.minutes} min logged`}</small></div>
      <div className="session-focus"><span>{session.track}</span><strong>{session.topic}</strong>
        {(session.id.startsWith('jan-2027-') && (session.track === 'Java' || session.track === 'Flexible review')) &&
          <a href="/knowledge/java?topic=methods">Open Methods and scope →</a>}</div>
      <div className="session-actions">
        <button type="button" className="planner-text-button" onClick={() => openEdit(session)}>Edit</button><button type="button" className="planner-text-button remove" onClick={() => removeSession(session.id)}>Remove</button>
        <form onSubmit={event => logTime(event, session.id)}><label className="sr-only" htmlFor={`minutes-${session.id}`}>Actual study minutes</label><input id={`minutes-${session.id}`} name="minutes" type="number" min="1" max="240" defaultValue={session.minutes ?? 60} required/><button type="submit">{session.minutes === null ? 'Log time' : 'Update time'}</button></form>
        </div>
    </article>)}</div> : <div className="planner-empty"><p>No session planned for this day yet.</p><button className="planner-text-button" onClick={openNewSession}>Choose a time and topic →</button></div>}

    {formOpen && <form className="planner-form" onSubmit={saveSession}><h3>{editingId ? 'Edit session' : 'Plan a one-hour session'}</h3>
      <div className="planner-form-grid"><label>Date<input type="date" min={weekStartKey} max={weekEndKey} value={date} onChange={event => setDate(event.target.value)} required/></label>
        <label>Start time<input type="time" value={time} onChange={event => setTime(event.target.value)} required/></label>
        <label>Track<select value={track} onChange={event => { setTrack(event.target.value); setTopic(defaultTopic(event.target.value)); }}>{tracks.map(item => <option key={item}>{item}</option>)}</select></label>
        <label className="topic-field">Session topic<input type="text" value={topic} onChange={event => setTopic(event.target.value)} maxLength={120} required/></label></div>
      <p>Suggested focus is editable. Keep each session to one clear topic. Adjust the plan as you learn.</p>
      <div className="planner-form-actions"><button type="button" className="planner-text-button" onClick={() => setFormOpen(false)}>Cancel</button><button type="submit">{editingId ? 'Save changes' : 'Add to calendar'}</button></div>
    </form>}
    {(storageError || !initial.readable) && <p className="planner-storage-error" role="alert">Browser storage unavailable or unreadable. Changes may only last until you leave this page.</p>}
    <p className="planner-footnote">Study time is self-reported. A logged hour tracks the habit; it does not by itself prove topic mastery or retention.</p>
  </section>;
}
