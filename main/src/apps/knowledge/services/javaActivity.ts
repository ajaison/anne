import type { Card } from '../types/index.ts';
import { displayChoice, splitChoiceAnswer } from './multipleChoice.ts';

export const answerKey = 'anne:java-practice:v1';
export type Answers = Record<string, boolean>;

export function readAnswers(): Answers {
  const saved = JSON.parse(localStorage.getItem(answerKey) ?? '{}');
  if (!saved || typeof saved !== 'object' || Array.isArray(saved)) throw new Error('Invalid lesson data');
  return Object.fromEntries(Object.entries(saved).filter(([,value]) => typeof value === 'boolean')) as Answers;
}

type Lesson = { key: string; cards: { key: string; question: string; correct_option: string }[] };
export const questionKey = (topic: string, lesson: string, card: string) => [topic,lesson,card].join('/');

// Match only an identical prompt and answer within the same Java topic.
// The set is for coverage only. Never manufacture a graded answer or review date.
export function attemptedQuestions(topic: string, lessons: Lesson[], answers: Answers,
  cards: Pick<Card, 'question' | 'answer' | 'card_type'>[]) {
  const prompts = new Set<string>();
  const signature = (question: string, answer: string) => JSON.stringify([question,displayChoice(answer)]);
  for (const card of cards) {
    if (card.card_type !== 'multiple_choice') continue;
    prompts.add(signature(card.question, splitChoiceAnswer(card.answer).correctOption));
  }
  const attempted = new Set<string>();
  for (const lesson of lessons) for (const q of lesson.cards) {
    const id = questionKey(topic, lesson.key, q.key);
    if (typeof answers[id] === 'boolean' || prompts.has(signature(q.question,q.correct_option))) attempted.add(id);
  }
  return attempted;
}

const links: Record<string, string[]> = {
  'types/values': ['primitives and references'], 'types/initialization': ['variables and assignment'],
  'types/evaluation': ['operators', 'expressions'], 'types/bits-shifts': ['operators'],
  'control-flow/for-boundaries': ['loops'], 'control-flow/while-do': ['loops'],
  'methods/passing': ['parameter passing'], 'objects/construction': ['constructors'],
  'objects/dispatch': ['polymorphism'], 'generics/wildcards': ['wildcards'],
  'generics/erasure': ['type erasure'], 'collections/mutation': ['mutability and collection APIs'],
  'lambdas/targets': ['functional interfaces'], 'streams/collect': ['collectors'],
  'exceptions/handlers': ['try/catch/finally'], 'exceptions/closing': ['try-with-resources'],
  'concurrency/threads': ['threads'], 'jvm/frames': ['stack vs heap'],
};
const general: Record<string,string> = {
  methods: 'methods', 'control-flow': 'control flow', strings: 'strings',
  lambdas: 'lambdas', streams: 'streams', io: 'IO fundamentals',
};
export function startedTopics(keys: Iterable<string>) {
  const started = new Set<string>();
  for (const key of keys) {
    const [topic,lesson,question] = key.split('/');
    if (!question) continue;
    if (general[topic]) started.add(general[topic]);
    for (const name of links[topic + '/' + lesson] ?? []) started.add(name);
  }
  return started;
}
