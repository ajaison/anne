import { supabase } from './supabase';
import { newReviewId } from './reviewSaver';
import type { PreviewAttempt } from './previewEvidence';

export function createPreviewAttempt(input: Omit<PreviewAttempt, 'id' | 'created_at'>): PreviewAttempt {
  return { ...input, id: newReviewId(), created_at: new Date().toISOString() };
}

export async function savePreviewAttempt(attempt: PreviewAttempt): Promise<void> {
  if (!navigator.onLine) throw new Error('Connect to the internet, then retry saving this preview answer.');
  const { error } = await supabase.from('preview_attempts').insert(attempt);
  if (!error) return;
  if (error.code === '23505') {
    const { data, error: readError } = await supabase.from('preview_attempts').select('*').eq('id', attempt.id).single();
    if (!readError && data && Object.entries(attempt).every(([key, value]) => data[key] === value)) return;
  }
  throw new Error(`Could not save this preview answer: ${error.message}. Retry before moving on.`);
}

export async function loadPreviewEvidence(deckId: string): Promise<PreviewAttempt[]> {
  const rows: PreviewAttempt[] = [];
  for (let offset = 0; ; offset += 500) {
    const { data, error } = await supabase.from('preview_attempts').select('*').eq('deck_id', deckId)
      .order('created_at', { ascending: true }).order('id', { ascending: true }).range(offset, offset + 499);
    if (error) throw new Error(error.message);
    if (!data) throw new Error('No preview evidence was returned.');
    rows.push(...data as PreviewAttempt[]);
    if (data.length < 500) return rows;
  }
}
