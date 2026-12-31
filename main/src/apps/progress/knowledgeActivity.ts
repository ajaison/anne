import { supabase } from '../knowledge/services/supabase';
import { attemptedQuestions, readAnswers, startedTopics } from '../knowledge/services/javaActivity';
import { pathwayForProject, getPathway } from '../knowledge/curricula/pathways';
import { resolvePathwayTopics } from '../knowledge/services/pathwayProgress';
import type { Card, Deck } from '../knowledge/types';

async function countActivity(table: 'review_history' | 'preview_attempts') {
  let query = supabase.from(table).select('created_at', { count: 'exact' });
  if (table === 'preview_attempts') query = query.eq('skipped', false);
  const { data, count, error } = await query.order('created_at', { ascending: false }).limit(1);
  if (error || count == null) throw new Error('Activity unavailable');
  return { count, last: data?.[0]?.created_at as string | undefined };
}

async function reviewedJavaCards() {
  const projects = await supabase.from('projects').select('id,name');
  if (projects.error) throw projects.error;
  const java = projects.data.filter(p => pathwayForProject(p.name)?.id === 'java-core');
  const groups = new Map<string,Pick<Card,'question'|'answer'|'card_type'>[]>();
  for (const project of java) {
    const decks = await supabase.from('decks').select('id,project_id,name').eq('project_id', project.id);
    if (decks.error) throw decks.error;
    const matched = resolvePathwayTopics(getPathway('java-core')!, decks.data as Deck[], project.id);
    const deckTopics = new Map(matched.flatMap(t => t.decks.map(d => [d.id,t.id] as const)));
    if (!deckTopics.size) continue;
    for (let offset = 0; ; offset += 250) {
      const page = await supabase.from('cards')
        .select('id,deck_id,question,answer,card_type,review_history!inner(id)')
        .in('deck_id',[...deckTopics.keys()]).eq('card_type','multiple_choice')
        .order('id').range(offset,offset+249).limit(1,{referencedTable:'review_history'});
      if (page.error) throw page.error;
      for (const row of page.data) {
        const key = deckTopics.get(row.deck_id)!;
        const cards = groups.get(key) ?? [];
        cards.push(row);
        groups.set(key,cards);
      }
      if (page.data.length < 250) break;
    }
  }
  return groups;
}

export async function knowledgeActivity() {
  const [{topics}, reviews, previews, remote] = await Promise.all([
    import('../knowledge/javaLibrary'),
    countActivity('review_history').catch(() => null),
    countActivity('preview_attempts').catch(() => null),
    reviewedJavaCards().catch(() => null),
  ]);
  let local;
  try { local = readAnswers(); } catch { local = null; }
  const keys = new Set<string>();
  const lessons = topics.map(topic => {
    const cards = remote?.get(topic.id) ?? [];
    const attempts = attemptedQuestions(topic.id, topic.lessons, local ?? {}, cards);
    for (const key of attempts) keys.add(key);
    return { id: topic.id, title: topic.title, attempted: attempts.size, count: topic.count };
  });
  return { reviews, previews, lessons, attempted: keys.size, started: startedTopics(keys),
    total: lessons.reduce((sum,t) => sum+t.count,0), localAvailable: !!local, matched: !!remote };
}
