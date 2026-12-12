import { Link } from 'react-router-dom';
import { BookOpen, Cake, ListChecks } from 'lucide-react';
import './HubDashboard.css';

export default function HubDashboard() {
  return <main className="anne-home"><div className="anne-shell">
    <h1>Your apps</h1>
    <div className="anne-grid">
      <section className="anne-panel"><BookOpen aria-hidden="true" /><h2>Knowledge</h2>
        <p>Review due cards or explore a topic before your next lesson.</p>
        <Link className="anne-primary" to="/knowledge/review?duration=15">15-minute review</Link>
        <Link to="/knowledge/prelearn">10-minute preview</Link>
        <Link to="/knowledge">Browse knowledge</Link>
      </section>
      <section className="anne-panel"><ListChecks aria-hidden="true" /><h2>Learning Progress</h2>
        <p>Pick up your next task and see the topics you’ve covered.</p>
        <Link to="/progress">Open learning progress</Link>
      </section>
      <section className="anne-panel"><Cake aria-hidden="true" /><h2>Birthday Adventure</h2>
        <p>Play the birthday games and open your letter.</p>
        <Link to="/birthday">Open Birthday Adventure</Link>
      </section>
    </div>
  </div></main>;
}
