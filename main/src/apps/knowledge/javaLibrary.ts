import { getPathway } from './curricula/pathways';
import foundation from '../../../cards/pathways/java_foundations_1_2.json';
import first from '../../../cards/pathways/java_types_depth_1.json';
import second from '../../../cards/pathways/java_types_depth_2.json';
import flow from '../../../cards/pathways/java_control_flow_curriculum.json';
import core from '../../../cards/pathways/java_core_3_15.json';
import methods from '../../../cards/pathways/java_methods.json';



export type Question = Pick<typeof core.topics[number]['concepts'][number]['cards'][number],
  'key' | 'question' | 'correct_option' | 'distractors' | 'explanation' | 'source'>;
type Lesson = { key: string; title: string; objective: string; cards: Question[] };
const types = new Map<string, Lesson>();
for (const pack of [foundation, first, second]) {
  for (const lesson of pack.topics[0].concepts) {
    const existing = types.get(lesson.key);
    if (existing) existing.cards.push(...lesson.cards);
    else types.set(lesson.key, { ...lesson, cards: [...lesson.cards] });
  }
}
const pathway = getPathway('java-core')!;
export const topics = pathway.topics.map(topic => {
  const pack = topic.id === 'methods' ? methods.topics[0] : core.topics.find(item => item.key === topic.id);
  const lessons: Lesson[] = topic.id === 'types' ? [...types.values()] :
    topic.id === 'control-flow' ? flow.topics[0].concepts : pack?.concepts ?? [];
  const task = pack?.task ?? (topic.id === 'types'
    ? 'Calculate an order total in cents. Test integer division and a possible overflow.'
    : 'Write a request router with a switch and a guard for missing input.');
  return { ...topic, lessons, task, count: lessons.reduce((sum, lesson) => sum + lesson.cards.length, 0) };
});
