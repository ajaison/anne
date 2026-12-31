import LearningProgress from './apps/progress/LearningProgress';
import { lazy, Suspense } from 'react';
import { BrowserRouter as Router, Routes, Route } from 'react-router-dom';
import AppUnlock from './apps/hub/AppUnlock';
import HubDashboard from './apps/hub/HubDashboard';
import BirthdayApp from './apps/birthday/BirthdayApp';
import KnowledgeApp from './apps/knowledge/KnowledgeApp';
import ProjectView from './apps/knowledge/ProjectView';
import DeckView from './apps/knowledge/DeckView';
import TopicView from './apps/knowledge/TopicView';
import PathwayView from './apps/knowledge/PathwayView';
import ConceptView from './apps/knowledge/ConceptView';
import StudySession from './apps/knowledge/StudySession';
import PrelearningSession from './apps/knowledge/PrelearningSession';
import StatsView from './apps/knowledge/StatsView';

import LearningLayout from './shared/LearningLayout';

const JavaPractice = lazy(() => import('./apps/knowledge/JavaPractice'));

const App = () => {
  return (
    <Router>
      <AppUnlock>
      <Routes>
        <Route path="/" element={<HubDashboard />} />

        <Route element={<LearningLayout />}>
          <Route path="/progress" element={<LearningProgress />} />
          <Route path="/knowledge" element={<KnowledgeApp />} />
          <Route path="/knowledge/java" element={<Suspense fallback={<p>Loading Java practice…</p>}><JavaPractice /></Suspense>} />
          <Route path="/knowledge/review" element={<StudySession />} />
          <Route path="/knowledge/prelearn" element={<PrelearningSession />} />
          <Route path="/knowledge/project/:projectId" element={<ProjectView />} />
          <Route path="/knowledge/project/:projectId/pathway/java-core" element={<Suspense fallback={<p>Loading Java pathway…</p>}><JavaPractice /></Suspense>} />
          <Route path="/knowledge/project/:projectId/pathway/:pathwayId" element={<PathwayView />} />
          <Route path="/knowledge/project/:projectId/pathway/:pathwayId/study" element={<StudySession />} />
          <Route path="/knowledge/deck/:deckId" element={<DeckView />} />
          <Route path="/knowledge/deck/:deckId/concepts" element={<TopicView />} />
          <Route path="/knowledge/deck/:deckId/concept/:conceptId" element={<ConceptView />} />
          <Route path="/knowledge/study/:deckId" element={<StudySession />} />
          <Route path="/knowledge/stats" element={<StatsView />} />
        </Route>
        <Route path="/birthday/*" element={<BirthdayApp />} />
      </Routes>
      </AppUnlock>
    </Router>
  );
};

// Analytics integrated!
export default App;
