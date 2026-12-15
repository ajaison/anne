export interface PreviewAttempt {
  id: string;
  session_id: string;
  card_id: string;
  deck_id: string;
  concept_id: string | null;
  first_attempt: boolean;
  correct: boolean;
  skipped: boolean;
  created_at: string;
}

export interface PreviewTopicSummary {
  conceptId: string | null;
  attempts: number;
  correct: number;
  skipped: number;
  sessions: number;
}

export function summarizePreviewEvidence(rows: PreviewAttempt[]): PreviewTopicSummary[] {
  const topics = new Map<string, PreviewTopicSummary>();
  for (const row of rows) {
    const key = row.concept_id ?? '';
    const summary = topics.get(key) ?? { conceptId: row.concept_id, attempts: 0, correct: 0, skipped: 0, sessions: 0 };
    if (row.skipped) summary.skipped += 1;
    else {
      summary.attempts += 1;
      if (row.correct) summary.correct += 1;
    }
    topics.set(key, summary);
  }
  for (const [key, summary] of topics) {
    summary.sessions = new Set(rows.filter(row => (row.concept_id ?? '') === key).map(row => row.session_id)).size;
  }
  return [...topics.values()].sort((a, b) => (a.conceptId ?? '').localeCompare(b.conceptId ?? ''));
}

