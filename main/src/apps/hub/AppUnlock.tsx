import { useState, type ReactNode } from 'react';

const storageKey = 'anne.unlocked.v1';

export default function AppUnlock({ children }: { children: ReactNode }) {
  const [open, setOpen] = useState(() => {
    try { return sessionStorage.getItem(storageKey) === 'yes'; }
    catch { return false; }
  });
  const [password, setPassword] = useState('');
  const [error, setError] = useState(false);
  if (open) return children;

  return <main className="anne-home"><form className="anne-panel anne-unlock" onSubmit={event => {
    event.preventDefault();
    if (password !== 'xxxx') { setError(true); return; }
    try { sessionStorage.setItem(storageKey, 'yes'); } catch { /* In-memory unlock still works. */ }
    setPassword('');
    setOpen(true);
  }}>
    <h1>Unlock Anne</h1>
    <label htmlFor="site-password">Password</label>
    <input id="site-password" type="password" autoComplete="current-password" required
      value={password} onChange={event => { setPassword(event.target.value); setError(false); }} />
    {error && <p role="alert">Incorrect password. Try again.</p>}
    <button className="anne-primary">Unlock</button>
  </form></main>;
}
