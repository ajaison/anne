export const REVIEW_DURATION_MS = 15 * 60 * 1000;

/** Use wall-clock time so backgrounded phone tabs do not lose elapsed time. */
export function remainingReviewSeconds(startedAt: number, now: number): number {
  return Math.ceil(Math.max(0, REVIEW_DURATION_MS - Math.max(0, now - startedAt)) / 1000);
}

export function formatReviewTime(seconds: number): string {
  const whole = Math.max(0, Math.floor(seconds));
  return `${Math.floor(whole / 60)}:${String(whole % 60).padStart(2, '0')}`;
}
