import { test } from 'node:test';
import assert from 'node:assert/strict';
import { REVIEW_DURATION_MS, remainingReviewSeconds, formatReviewTime } from '../src/apps/knowledge/services/reviewTimer.ts';

test('review timer follows wall-clock time and never becomes negative', () => {
  const start = 1_000_000;
  assert.equal(remainingReviewSeconds(start, start), 900);
  assert.equal(remainingReviewSeconds(start, start + 60_000), 840);
  assert.equal(remainingReviewSeconds(start, start + REVIEW_DURATION_MS + 1000), 0);
  assert.equal(remainingReviewSeconds(start, start - 1000), 900);
  assert.equal(formatReviewTime(840), '14:00');
  assert.equal(formatReviewTime(7), '0:07');
});
