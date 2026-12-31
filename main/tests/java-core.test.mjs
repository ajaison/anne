import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { choiceProblem } from '../src/apps/knowledge/services/multipleChoice.ts';
import { getPathway } from '../src/apps/knowledge/curricula/pathways.ts';

const read = path => readFileSync(new URL('../' + path, import.meta.url), 'utf8');
const load = name => JSON.parse(read('cards/pathways/java_' + name + '.json'));
const pack = load('core_3_15');
const java = getPathway('java-core');

test('the practice library covers all Java topics, with unique questions and usable answers', () => {
  const topics = ['foundations_1_2','types_depth_1','types_depth_2','control_flow_curriculum']
    .map(name => load(name).topics[0]).concat(pack.topics);
  const keys = new Set(), questions = new Set(), concepts = new Set();
  assert.deepEqual([...new Set(topics.map(t => t.key))], java.topics.map(t => t.id));
  for (const t of topics) {
    const target = java.topics.find(item => item.id === t.key);
    assert.equal(t.title, target.title);
    for (const c of t.concepts) {
      concepts.add(t.key + '/' + c.key);
      for (const q of c.cards) {
        const id = [t.key,c.key,q.key].join('/');
        assert.ok(!keys.has(id),id);
        keys.add(id);
        const prompt = q.question.trim().replace(/\s+/g,' ');
        assert.ok(!questions.has(prompt), id);
        questions.add(prompt);
        assert.equal(choiceProblem(q.correct_option,q.distractors),undefined,id);
        assert.ok(q.explanation.trim() && !q.correct_option.includes('\n\n'),id);
        assert.equal(new URL(q.source).hostname,'docs.oracle.com');
        if (pack.topics.includes(t)) {
          assert.ok(c.learning_order && q.learning_order && t.task);
          if (q.is_code) {
            assert.ok(q.question.includes(q.verification.code), id);
            assert.equal(q.verification.expected,q.correct_option);
          }
        }
      }
    }
  }
  assert.equal(concepts.size,57);
  assert.equal(keys.size,347);
});

test('additive seed matches the new pack without replacing learner records', () => {
  const sql = read('supabase/seeds/java_core_3_15.sql');
  const payload = sql.split('$java_pack$');
  assert.equal(payload.length,3);
  assert.deepEqual(JSON.parse(payload[1]),JSON.parse(JSON.stringify(pack,
    (k,v) => ['verification','task'].includes(k) ? undefined : v)));
  assert.match(sql,/ON CONFLICT \(id\) DO NOTHING/);
  assert.doesNotMatch(payload[2],/\b(?:DELETE|UPDATE|DROP|TRUNCATE|review_history)\b/i);
  assert.match(sql,/COMMIT;\s*$/);
});
