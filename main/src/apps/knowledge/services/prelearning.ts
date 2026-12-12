import type { Card, ConceptReview } from '../types/index.ts';
import { choiceProblem } from './multipleChoice.ts';
import { compareLearningOrder } from './learningOrder.ts';

/** Exploratory questions do not participate in spaced-repetition scheduling. */
export function prelearningQueue(cards: Card[], reviews: ConceptReview[], deckId: string, conceptId: string) {
  const reviewed = new Set(reviews.map(review => review.card_id));
  return cards.filter(card => card.deck_id === deckId && (!conceptId || card.concept_id === conceptId) &&
    card.card_type === 'multiple_choice' && !choiceProblem(card.answer, card.distractors))
    .sort((a, b) => Number(a.repetitions > 0 || reviewed.has(a.id)) - Number(b.repetitions > 0 || reviewed.has(b.id)) || compareLearningOrder(a, b))
    .slice(0, 20);
}
export function prelearningSeconds(startedAt: number, now: number) {
  return Math.ceil(Math.max(0, 600000 - Math.max(0, now - startedAt)) / 1000);
}
