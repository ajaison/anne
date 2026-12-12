import { test } from 'node:test';
import assert from 'node:assert/strict';
import { isMixedStudyProject, mixedStudyQueue } from '../src/apps/knowledge/services/mixedReview.ts';

const now = new Date('2026-12-05T12:00:00Z');
const makeCard = (id, deck, date, extra = {}) => ({ id, deck_id: deck, question: id,
  answer: 'correct', distractors: ['one', 'two', 'three'], card_type: 'multiple_choice',
  repetitions: 1, next_review: date, ...extra });

test('includes learning subjects without including unrelated personal projects', () => {
  assert.equal(isMixedStudyProject('  React Fundamentals '), true);
  assert.equal(isMixedStudyProject('Java'), true);
  assert.equal(isMixedStudyProject('TypeScript'), true);
  assert.equal(isMixedStudyProject('Birthday'), false);
  assert.equal(isMixedStudyProject('Java study notes'), false);
});

test('selects oldest due across subjects, including a reset legacy review', () => {
  const cards = [makeCard('java', 'j', '2026-12-04T00:00:00Z'),
    makeCard('react', 'r', '2026-12-01T00:00:00Z', { repetitions: 0 }),
    makeCard('future', 'j', '2026-12-10T00:00:00Z'),
    makeCard('new', 'r', '2026-12-10T00:00:00Z', { repetitions: 0 })];
  const reviews = [{ id: 'review', card_id: 'react' }];
  const queue = mixedStudyQueue({ cards, concepts: [], reviews }, now);
  assert.deepEqual(queue.cards.map(card => card.id), ['react', 'java', 'new']);
  assert.equal(queue.dueCount, 2);
  assert.equal(queue.newCount, 1);
});

test('excludes invalid choices and broken concept links; caps new questions', () => {
  const cards = Array.from({ length: 8 }, (_, i) => makeCard(`new${i}`, 'j', '2026-12-10T00:00:00Z', { repetitions: 0 }));
  cards.push(makeCard('broken', 'j', '2026-12-01T00:00:00Z', { concept_id: 'wrong' }));
  cards.push(makeCard('invalid', 'j', '2026-12-01T00:00:00Z', { distractors: [] }));
  const queue = mixedStudyQueue({ cards, concepts: [], reviews: [] }, now);
  assert.equal(queue.cards.length, 5);
  assert.equal(queue.newCount, 5);
  assert.equal(queue.dueCount, 0);
});

test('due backlog takes priority over new cards and reports remaining due', () => {
  const cards = Array.from({ length: 22 }, (_, i) => makeCard(`due${i}`, 'j', '2026-12-01T00:00:00Z'));
  cards.push(makeCard('new', 'r', '2026-12-10T00:00:00Z', { repetitions: 0 }));
  const queue = mixedStudyQueue({ cards, concepts: [], reviews: [] }, now);
  assert.equal(queue.cards.length, 20);
  assert.equal(queue.newCount, 0);
  assert.equal(queue.remainingDue, 2);
});
