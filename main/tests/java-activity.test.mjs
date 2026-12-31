import test from 'node:test';
import assert from 'node:assert/strict';
import { attemptedQuestions, startedTopics } from '../src/apps/knowledge/services/javaActivity.ts';

const lessons = [{key:'passing',cards:[
  {key:'copy',question:'Copy?',correct_option:'5'},
  {key:'mutate',question:'Mutate?',correct_option:'7'},
  {key:'replace',question:'Replace?',correct_option:'9'},
]}];
const review = {card_type:'multiple_choice',question:'Copy?',answer:'`5`\n\nFeedback'};

test('one question seen locally and in several saved reviews counts once, even after a wrong answer', () => {
  const answers = {'methods/passing/copy':false,'methods/passing/unknown':true};
  const keys = attemptedQuestions('methods',lessons,answers,[review,review,
    {...review,question:'Mutate?',answer:'7\n\nNew explanation'}]);
  assert.deepEqual([...keys],['methods/passing/copy','methods/passing/mutate']);
  assert.deepEqual([...startedTopics(keys)],['methods','parameter passing']);
});

test('edits, unrelated topics and self-rated cards cannot claim matching lesson coverage', () => {
  const keys = attemptedQuestions('methods',lessons,{'other/passing/copy':true},[
    {...review,question:'Different prompt'}, {...review,answer:'4'}, {...review,card_type:'classic'},
  ]);
  assert.equal(keys.size,0);
  assert.equal(startedTopics(keys).size,0);
});

test('only mapped roadmap entries get a start signal', () => {
  assert.deepEqual([...startedTopics(['methods/parameters/call','arrays/stores/view'])],['methods']);
  assert.deepEqual([...startedTopics(['control-flow/for-boundaries/increment'])],['control flow','loops']);
});
