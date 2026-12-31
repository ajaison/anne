import type { Card, Concept, ConceptReview, Deck } from '../types/index.ts';
import type { ReviewAttempt } from './reviewSaver.ts';
import { scheduleReview, type CardSchedule } from './scheduler.ts';
import type { topics } from '../javaLibrary.ts';

type Topic = typeof topics[number];
type Lesson = Topic['lessons'][number];
export type SavedChoice = { card: Card; concept: Concept; deck: Deck; review: ConceptReview };
type Intent = { id: string; created_at: string; correct: boolean };
export function lessonIntent(project: string, topic: Topic, lesson: Lesson,
  question: Lesson['cards'][number], intent: Intent) {
  const { id, title, objective, deckNames } = topic;
  const metadata = { key: lesson.key, title: lesson.title, objective: lesson.objective,
    learning_order: 'learning_order' in lesson ? lesson.learning_order : undefined };
  return { ...intent, project, topic: { id, title, objective, names: [title,...deckNames] },
    lesson: metadata, question };
}
export type LessonIntent = ReturnType<typeof lessonIntent>;
export function studyIntent(attempt: ReviewAttempt) {
  return { id: attempt.id, created_at: attempt.created_at, correct: attempt.result.correct,
    card_id: attempt.card.id, concept_id: attempt.card.concept_id };
}
type Request = (LessonIntent | ReturnType<typeof studyIntent>) & {
  expected: Omit<CardSchedule,'next_review'> & {next_review?: string}; stats: CardSchedule;
};

export async function saveChoice(send: (request: Request) => Promise<SavedChoice | { refresh: Card }>,
  intent: LessonIntent | ReturnType<typeof studyIntent>, initial?: CardSchedule) {
  let base = initial ?? { repetitions: 0, interval: 0, ease_factor: 2.5, next_review: '' };
  for (let i = 0; i < 3; i++) {
    const { repetitions, interval, ease_factor, next_review } = base;
    const stats = scheduleReview(base, intent.correct ? 'good' : 'again', new Date(intent.created_at));
    const response = await send({ ...intent, stats, expected: {
      repetitions, interval, ease_factor, next_review: next_review || undefined,
    } });
    if ('refresh' in response) {
      base = response.refresh;
      continue;
    }
    if (response.review.id !== intent.id || response.review.card_id !== response.card.id ||
      response.review.correct !== intent.correct) throw new Error('Could not verify the saved review.');
    return response;
  }
  throw new Error('The card changed on another device. Retry to save your answer.');
}
