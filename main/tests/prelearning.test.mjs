import test from 'node:test';
import assert from 'node:assert/strict';
import { prelearningQueue, prelearningSeconds } from '../src/apps/knowledge/services/prelearning.ts';
import { summarizePreviewEvidence } from '../src/apps/knowledge/services/previewEvidence.ts';
const card = (id, deck, concept, repetitions = 0) => ({ id, deck_id: deck, concept_id: concept, question: id, answer: 'yes\n\nwhy', distractors: ['no', 'maybe', 'other'], card_type: 'multiple_choice', repetitions, next_review: '', interval: 0, ease_factor: 2.5 });
test('preview picks valid questions from the selected topic, prioritising unseen without mutating schedules', () => {
 const cards = [card('seen', 'd', 'c', 1), card('new', 'd', 'c'), card('other', 'other', 'c'), card('different', 'd', 'other'), {...card('bad', 'd', 'c'), distractors: []}];
 const before = JSON.stringify(cards);
 assert.deepEqual(prelearningQueue(cards, [], 'd', 'c').map(x => x.id), ['new','seen']);
 assert.equal(JSON.stringify(cards), before);
 assert.equal(prelearningQueue(cards, [{card_id: 'new'}], 'd', 'c').length, 2);
});
test('ten minute countdown uses wall time and never forces a negative value', () => {
 assert.equal(prelearningSeconds(1000,1000),600);
 assert.equal(prelearningSeconds(1000,301000),300);
 assert.equal(prelearningSeconds(1000,601001),0);
});
test('preview evidence summarizes saved attempts by detailed concept without treating skips as incorrect answers', () => {
 const summary = summarizePreviewEvidence([
  { concept_id: 'c1', session_id: 's1', correct: true, skipped: false },
  { concept_id: 'c1', session_id: 's1', correct: false, skipped: false },
  { concept_id: 'c1', session_id: 's2', correct: false, skipped: true },
  { concept_id: null, session_id: 's2', correct: false, skipped: false },
 ]);
 assert.deepEqual(summary, [
  { conceptId: null, attempts: 1, correct: 0, skipped: 0, sessions: 1 },
  { conceptId: 'c1', attempts: 2, correct: 1, skipped: 1, sessions: 2 },
 ]);
});
