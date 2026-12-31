import test from 'node:test';
import assert from 'node:assert/strict';
import { lessonIntent, saveChoice, studyIntent } from '../src/apps/knowledge/services/choiceReview.ts';
import { createReviewSaver } from '../src/apps/knowledge/services/reviewSaver.ts';
import { dailyStudyQueue } from '../src/apps/knowledge/services/dailyStudy.ts';
import { getPathway } from '../src/apps/knowledge/curricula/pathways.ts';

const java = getPathway('java-core');
const topic = java.topics.find(t => t.id === 'methods');
const question = {key:'argument',question:'Q',correct_option:'A',distractors:['B','C','D']};
const lesson = {key:'passing',title:'Passing',objective:'Learn',cards:[question,{}]};
const intent = lessonIntent('project',topic,lesson,question,
  {id:'event',correct:true,created_at:'2027-01-11T07:00:00Z'});
const card = { id:'card',deck_id:'deck',concept_id:'concept', card_type:'multiple_choice',
  answer:'A',distractors:question.distractors,interval:1,repetitions:1,ease_factor:2.5,
  next_review:'2027-01-11T06:00:00Z' };
function saved(request) {
  return {card:{...card,...request.stats},review:{id:request.id,correct:request.correct,
    concept_id:'concept',card_id:'card',exercise_id:'card'}};
}

test('lesson sends one question and retries the same event against a newer device schedule',async()=>{
  const calls = [];
  const result = await saveChoice(async request => {
    calls.push(request);
    return calls.length === 1 ? {refresh:card} : saved(request);
  },intent);
  assert.equal(calls.length,2);
  assert.equal(calls[0].lesson.cards,undefined);
  assert.ok(calls[0].topic.names.includes('Methods'));
  assert.equal(calls[1].id,calls[0].id);
  assert.equal(calls[1].created_at,calls[0].created_at);
  assert.equal(calls[1].expected.next_review,card.next_review);
  assert.equal(result.card.interval,6);
  assert.equal(result.card.repetitions,2);
});

test('a missed lesson question moves to due tomorrow and stays out of new cards',async()=>{
  const result = await saveChoice(saved,{...intent,correct:false},card);
  const queue = now => dailyStudyQueue(java,'project',[{id:'deck',project_id:'project',name:'Methods'}],
    [{id:'concept',deck_id:'deck'}],[result.card],[result.review],now);
  assert.equal(queue(new Date(intent.created_at)).cards.length,0);
  assert.equal(queue(new Date(result.card.next_review)).dueCount,1);
  assert.equal(result.card.repetitions,0);
});

test('unconfirmed or unstable saves cannot be shown as successful',async()=>{
  await assert.rejects(saveChoice(async()=>({refresh:card}),intent),/another device/);
  await assert.rejects(saveChoice(async request=>saved({...request,id:'wrong'}),intent),/verify/);
});

test('atomic study save avoids a second history insert even if caching needs retry',async()=>{
  let writes = 0, caches = 0;
  const saver = createReviewSaver({
    online:()=>true,newId:()=>intent.id,keepPending:()=>{},
    saveStats:async attempt=>{
      writes++;
      const result = await saveChoice(saved,studyIntent(attempt),card);
      assert.equal(result.card.interval,6);
      return 'withHistory';
    },
    saveHistory:async()=>assert.fail('duplicate history'),
    saveCache:async()=>{ if (!caches++) throw new Error('cache'); },
  });
  const result = {card,correct:true,mode:'multiple_choice',attempts:1,rating:'good'};
  await assert.rejects(saver.submit(card,'good',result),/cache/);
  await saver.submit(card,'good',result);
  assert.equal(writes,1);
  assert.equal(saver.getPending(),undefined);
});
