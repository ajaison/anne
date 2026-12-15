import { useEffect, useState, type FormEvent } from 'react';
import data from './summary.json';

type StudySession = {
  id: string;
  date: string;
  time: string;
  track: string;
  topic: string;
  minutes: number | null;
};

const storageKey = 'anne:study-plan:v1';
const tracks = ['React / TypeScript', 'Java', 'Flexible review', 'Workplace stack'];
const weekdayNames = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

function dateKey(date: Date) {
  return `${date.getFullYear()}-${String(date.getMonth() + 1).padStart(2, '0')}-${String(date.getDate()).padStart(2, '0')}`;
}

function readSessions(): StudySession[] {
  try {
    const stored: unknown = JSON.parse(localStorage.getItem(storageKey) ?? '[]');
    if (!Array.isArray(stored)) return [];
    return stored.filter((item): item is StudySession => item && typeof item.id === 'string' &&
      /^\d{4}-\d{2}-\d{2}$/.test(item.date) && typeof item.time === 'string' &&
      typeof item.track === 'string' && typeof item.topic === 'string' &&
      (item.minutes === null || (Number.isInteger(item.minutes) && item.minutes > 0)));
  } catch {
    return [];
  }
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
  if (track === 'Java') return 'Manual constructor injection';
  if (track === 'Workplace stack') return 'IDP to TeamCity automation flow';
  return 'Anne review or revisit a difficult topic';
}

export default function StudyPlanner() {
  const [sessions, setSessions] = useState<StudySession[]>(readSessions);
  const [selectedDate, setSelectedDate] = useState(dateKey(new Date()));
  const [formOpen, setFormOpen] = useState(false);
  const [editingId, setEditingId] = useState<string | null>(null);
  const [date, setDate] = useState(dateKey(new Date()));
  const [time, setTime] = useState('');
  const [track, setTrack] = useState(tracks[0]);
  const [topic, setTopic] = useState(defaultTopic(tracks[0]));
  const [storageError, setStorageError] = useState(false);

  useEffect(() => {
    try {
      localStorage.setItem(storageKey, JSON.stringify(sessions));
      setStorageError(false);
    } catch {
      setStorageError(true);
    }
  }, [sessions]);

  const today = new Date();
  const weekStart = mondayOf(today);
  const weekEnd = new Date(weekStart);
  weekEnd.setDate(weekStart.getDate() + 6);
  const weekStartKey = dateKey(weekStart);
  const weekEndKey = dateKey(weekEnd);
  const monthStart = new Date(today.getFullYear(), today.getMonth(), 1);
  const monthLength = new Date(today.getFullYear(), today.getMonth() + 1, 0).getDate();
  const leadingDays = (monthStart.getDay() + 6) % 7;
  const goalMinutes = data.weeklyStudyGoalMinutes ?? 240;
  const thisWeek = sessions.filter(item => item.date >= weekStartKey && item.date <= weekEndKey)
    .sort((a, b) => a.date.localeCompare(b.date) || a.time.localeCompare(b.time));
  const completedMinutes = thisWeek.reduce((sum, item) => sum + (item.minutes ?? 0), 0);
  const plannedMinutes = thisWeek.filter(item => item.minutes === null).length * 60;
  const selectedSessions = sessions.filter(item => item.date === selectedDate).sort((a, b) => a.time.localeCompare(b.time));
  const calendarDays = Array.from({ length: leadingDays + monthLength }, (_, index) =>
    index < leadingDays ? null : dateKey(new Date(today.getFullYear(), today.getMonth(), index - leadingDays + 1)));

  function openNewSession() {
    const chosenDate = selectedDate >= weekStartKey && selectedDate <= weekEndKey ? selectedDate : dateKey(today);
    setEditingId(null); setDate(chosenDate); setTime(''); setTrack(tracks[0]); setTopic(defaultTopic(tracks[0])); setFormOpen(true);
  }

  function openEdit(session: StudySession) {
    setEditingId(session.id); setDate(session.date); setTime(session.time); setTrack(session.track); setTopic(session.topic); setFormOpen(true);
  }

  function saveSession(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    if (!topic.trim() || date < weekStartKey || date > weekEndKey) return;
    const item: StudySession = { id: editingId ?? createId(), date, time, track, topic: topic.trim(), minutes: editingId ? sessions.find(value => value.id === editingId)?.minutes ?? null : null };
    setSessions(current => editingId ? current.map(value => value.id === editingId ? item : value) : [...current, item]);
    setSelectedDate(date); setFormOpen(false); setEditingId(null);
  }

  function logTime(event: FormEvent<HTMLFormElement>, sessionId: string) {
    event.preventDefault();
    const minutes = Number(new FormData(event.currentTarget).get('minutes'));
    if (!Number.isInteger(minutes) || minutes < 1 || minutes > 240) return;
    setSessions(current => current.map(item => item.id === sessionId ? { ...item, minutes } : item));
  }

  function removeSession(sessionId: string) {
    setSessions(current => current.filter(item => item.id !== sessionId));
  }

  return <section className="study-planner panel" id="study-plan" aria-labelledby="study-plan-title">
    <div className="planner-heading"><div><p className="planner-kicker">A PLAN THAT RESETS EACH WEEK</p><h2 id="study-plan-title">Study calendar</h2>
      <p>Schedule this week only. When a new week starts, make a fresh plan from what actually happened.</p></div>
      <button className="planner-add" onClick={openNewSession}>＋ Plan a session</button></div>

    <div className="planner-progress">
      <div><span>This week</span><strong>{Math.floor(completedMinutes / 60)}h {completedMinutes % 60}m <small>of {goalMinutes / 60}h</small></strong></div>
      <div><span>Scheduled</span><strong>{thisWeek.length} sessions <small>· {Math.floor(plannedMinutes / 60)}h planned</small></strong></div>
      <div className="planner-progress-bar" role="progressbar" aria-label="Study time logged this week" aria-valuemin={0} aria-valuemax={goalMinutes} aria-valuenow={Math.min(completedMinutes, goalMinutes)}><span style={{ width: `${Math.min(100, completedMinutes / goalMinutes * 100)}%` }}/></div>
      <p>Goal: two frontend hours, one Java hour and one flexible review or work hour. Log actual minutes after each session.</p>
    </div>

    <div className="planner-calendar-head"><h3>{today.toLocaleDateString('en-GB', { month: 'long', year: 'numeric' })}</h3><span>Current week: {prettyDate(weekStartKey, { day: 'numeric', month: 'short' })}–{prettyDate(weekEndKey, { day: 'numeric', month: 'short' })}</span></div>
    <div className="planner-weekdays" aria-hidden="true">{weekdayNames.map(name => <span key={name}>{name}</span>)}</div>
    <div className="planner-calendar-grid" role="group" aria-label="Current month calendar">
      {calendarDays.map((day, index) => {
        if (!day) return <span className="planner-day empty" key={`empty-${index}`} aria-hidden="true"/>;
        const daySessions = sessions.filter(item => item.date === day);
        const inWeek = day >= weekStartKey && day <= weekEndKey;
        const selected = selectedDate === day;
        const isToday = dateKey(today) === day;
        return <button key={day} className={`planner-day${inWeek ? ' current-week' : ''}${selected ? ' selected' : ''}${isToday ? ' today' : ''}`} onClick={() => setSelectedDate(day)} aria-label={`${prettyDate(day)}, ${daySessions.length} planned session${daySessions.length === 1 ? '' : 's'}${inWeek ? ', current week' : ''}`} aria-pressed={selected}>
          <span className="day-number">{Number(day.slice(-2))}{isToday && <small>Today</small>}</span>
          {daySessions.length > 0 && <span className="day-markers" aria-hidden="true">{daySessions.slice(0, 3).map(item => <i key={item.id} className={item.minutes !== null ? 'done' : ''}/>)}{daySessions.length > 3 && <small>+{daySessions.length - 3}</small>}</span>}
        </button>;
      })}
    </div>
    <p className="planner-device-note">Amber dots are planned sessions; green dots have time logged. Your plan is saved in this browser. Future weeks are left open until they begin.</p>

    <div className="planner-day-heading"><div><p className="planner-kicker">{selectedDate >= weekStartKey && selectedDate <= weekEndKey ? 'THIS WEEK' : 'MONTH VIEW'}</p><h3>{prettyDate(selectedDate)}</h3></div>
      {selectedDate >= weekStartKey && selectedDate <= weekEndKey && <button className="planner-text-button" onClick={openNewSession}>＋ Add session</button>}</div>
    {selectedSessions.length ? <div className="planner-session-list">{selectedSessions.map(session => <article className="planner-session" key={session.id}>
      <div className="session-time">{session.time}<small>{session.minutes === null ? 'Planned' : `${session.minutes} min logged`}</small></div>
      <div className="session-focus"><span>{session.track}</span><strong>{session.topic}</strong></div>
      <div className="session-actions">{session.date >= weekStartKey && session.date <= weekEndKey ? <>
        <button type="button" className="planner-text-button" onClick={() => openEdit(session)}>Edit</button><button type="button" className="planner-text-button remove" onClick={() => removeSession(session.id)}>Remove</button>
        <form onSubmit={event => logTime(event, session.id)}><label className="sr-only" htmlFor={`minutes-${session.id}`}>Actual study minutes</label><input id={`minutes-${session.id}`} name="minutes" type="number" min="1" max="240" defaultValue={session.minutes ?? 60} required/><button type="submit">{session.minutes === null ? 'Log time' : 'Update time'}</button></form>
        </> : <span className="past-log-label">{session.minutes === null ? 'Not logged' : 'Time recorded'}</span>}</div>
    </article>)}</div> : <div className="planner-empty"><p>{selectedDate >= weekStartKey && selectedDate <= weekEndKey ? 'No session planned for this day yet.' : 'No session logged on this date.'}</p>{selectedDate >= weekStartKey && selectedDate <= weekEndKey && <button className="planner-text-button" onClick={openNewSession}>Choose a time and topic →</button>}</div>}

    {formOpen && <form className="planner-form" onSubmit={saveSession}><h3>{editingId ? 'Edit session' : 'Plan a one-hour session'}</h3>
      <div className="planner-form-grid"><label>Date<input type="date" min={weekStartKey} max={weekEndKey} value={date} onChange={event => setDate(event.target.value)} required/></label>
        <label>Start time<input type="time" value={time} onChange={event => setTime(event.target.value)} required/></label>
        <label>Track<select value={track} onChange={event => { setTrack(event.target.value); setTopic(defaultTopic(event.target.value)); }}>{tracks.map(item => <option key={item}>{item}</option>)}</select></label>
        <label className="topic-field">Session topic<input type="text" value={topic} onChange={event => setTopic(event.target.value)} maxLength={120} required/></label></div>
      <p>Suggested focus is editable. Keep each session to one clear topic; change it next week if progress shifts.</p>
      <div className="planner-form-actions"><button type="button" className="planner-text-button" onClick={() => setFormOpen(false)}>Cancel</button><button type="submit">{editingId ? 'Save changes' : 'Add to calendar'}</button></div>
    </form>}
    {storageError && <p className="planner-storage-error" role="alert">Could not save this plan in browser storage.</p>}
    <p className="planner-footnote">Study time is self-reported. A logged hour tracks the habit; it does not by itself prove topic mastery or retention.</p>
  </section>;
}
