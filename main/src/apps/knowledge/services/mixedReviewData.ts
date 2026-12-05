import { supabase, fetchProjects } from './supabase';
import type { Card, Concept, ConceptReview, Deck, Project } from '../types';
import { isMixedStudyProject } from './mixedReview';

async function readAll<T>(table: string, field: string, ids: string[]): Promise<T[]> {
  const rows: T[] = [];
  for (let start = 0; start < ids.length; start += 100) {
    for (let offset = 0; ; offset += 500) {
      const { data, error } = await supabase.from(table).select('*').in(field, ids.slice(start, start + 100)).order('id').range(offset, offset + 499);
      if (error) throw new Error(error.message);
      if (!data) throw new Error(`No data returned for ${table}.`);
      rows.push(...data as T[]);
      if (data.length < 500) break;
    }
  }
  return rows;
}

export async function loadMixedStudyData() {
  const projectsResult = await fetchProjects();
  if (projectsResult.error) throw new Error(projectsResult.error.message);
  const projects = (projectsResult.data as Project[] | null ?? []).filter(project => isMixedStudyProject(project.name));
  const decks = await readAll<Deck>('decks', 'project_id', projects.map(project => project.id));
  const ids = decks.map(deck => deck.id);
  const [cards, concepts] = await Promise.all([
    readAll<Card>('cards', 'deck_id', ids), readAll<Concept>('concepts', 'deck_id', ids),
  ]);
  const reviews = await readAll<ConceptReview>('review_history', 'card_id', cards.map(card => card.id));
  return { projects, decks, cards, concepts, reviews };
}
