import type { Card, Concept, ConceptReview } from '../types/index.ts';
import { choiceProblem } from './multipleChoice.ts';
import { compareLearningOrder } from './learningOrder.ts';
import { DAILY_NEW_LIMIT, DAILY_SESSION_LIMIT } from './dailyStudy.ts';

export interface MixedStudyData {
  cards: Card[];
  concepts: Concept[];
  reviews: ConceptReview[];
}

// Explicit allowlist prevents unrelated personal projects entering a session.
const subjects = new Set(['java', 'react', 'react fundamentals', 'typescript', 'type script', 'javascript', 'css', 'html', 'guice']);
export const isMixedStudyProject = (name: string) => subjects.has(name.trim().toLowerCase().replace(/\s+/g, ' '));

/** Due questions across subjects first; legacy unlinked MC cards are eligible. */
export function mixedStudyQueue(data: MixedStudyData, now = new Date()) {
  const conceptDecks = new Map(data.concepts.map(concept => [concept.id, concept.deck_id]));
  const reviewed = new Set(data.reviews.map(review => review.card_id).filter((id): id is string => !!id));
  const ready = data.cards.filter(card => card.card_type === 'multiple_choice' &&
    !choiceProblem(card.answer, card.distractors) &&
    (!card.concept_id || conceptDecks.get(card.concept_id) === card.deck_id));
  const seen = (card: Card) => card.repetitions > 0 || reviewed.has(card.id);
  const due = ready.filter(card => seen(card) && Date.parse(card.next_review) <= now.getTime())
    .sort((a, b) => Date.parse(a.next_review) - Date.parse(b.next_review) || a.id.localeCompare(b.id));
  const unseen = ready.filter(card => !seen(card)).sort(compareLearningOrder);
  const dueCards = due.slice(0, DAILY_SESSION_LIMIT);
  const newCards = unseen.slice(0, Math.min(DAILY_NEW_LIMIT, DAILY_SESSION_LIMIT - dueCards.length));
  return { cards: [...dueCards, ...newCards], dueCount: dueCards.length, newCount: newCards.length,
    remainingDue: due.length - dueCards.length };
}
