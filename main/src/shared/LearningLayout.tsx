import { Link, NavLink, Outlet, useLocation } from 'react-router-dom';
import { ArrowUpRight, BookOpen, ChartNoAxesColumn, LayoutGrid, LibraryBig } from 'lucide-react';
import './learning.css';

export default function LearningLayout() {
  const {pathname} = useLocation();
  const stats = pathname === '/knowledge/stats';
  const focus = /\/(review|study)(\/|$)/.test(pathname);
  return <div className="learning-space">
    {!focus && <header className="learn-bar">
      <nav aria-label="Learning">
        <Link className="learn-brand" to="/knowledge"><LibraryBig size={22}/>Anne</Link>
        <div className="learn-tabs">
          <NavLink to="/knowledge" end={stats}><BookOpen size={17}/>Knowledge</NavLink>
          <NavLink to="/progress"><LayoutGrid size={17}/>Progress</NavLink>
          <NavLink to="/knowledge/stats"><ChartNoAxesColumn size={17}/>Stats</NavLink>
        </div>
        <Link className="learn-home" to="/">All apps <ArrowUpRight size={16}/></Link>
      </nav>
    </header>}
    <Outlet/>
  </div>;
}
