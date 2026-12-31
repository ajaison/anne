import test from 'node:test';
import assert from 'node:assert/strict';
import { loadPlan, savePlan, storageKey } from '../src/apps/progress/januaryPlan.ts';

function memory() {
  const data = new Map();
  return { getItem: key => data.get(key) ?? null, setItem: (key,value) => data.set(key,value) };
}

test('two weeks from Monday 11 January with the agreed weekly mix and zero logged minutes', () => {
  const plan = loadPlan(memory());
  assert.deepEqual(plan.map(s => s.date), [11,13,15,16,18,20,22,23].map(day => '2027-01-' + day));
  assert.equal(new Set(plan.map(s => s.id)).size, 8);
  for (const week of [plan.slice(0,4),plan.slice(4)]) {
    assert.deepEqual(week.map(s => new Date(s.date + 'T12:00:00').getDay()),[1,3,5,6]);
    assert.deepEqual(week.map(s => s.track), ['React / TypeScript','Java','React / TypeScript','Flexible review']);
    assert.ok(week.every(s => s.minutes === null && s.time === '07:00' && s.topic.length <= 120));
  }
});

test('existing sessions and time survive setup, collisions, edits, deletion and reload', () => {
  const storage = memory();
  const prior = {id:'prior', date:'2027-01-11',time:'07:00', track:'Java',topic:'My own plan',minutes:45};
  storage.setItem(storageKey, JSON.stringify([prior]));
  const plan = loadPlan(storage);
  assert.equal(plan.length, 8);
  assert.deepEqual(plan[0],prior);
  savePlan(storage,plan);
  const changed = loadPlan(storage).slice(0,-1);
  changed[1].time = '09:30';
  savePlan(storage,changed);
  assert.deepEqual(loadPlan(storage), changed);
  savePlan(storage,[]);
  assert.deepEqual(loadPlan(storage),[]);
});

test('a damaged saved plan cannot silently be replaced by defaults', () => {
  const storage = memory();
  storage.setItem(storageKey,'{bad');
  assert.throws(() => loadPlan(storage));
  assert.equal(storage.getItem(storageKey),'{bad');
});
