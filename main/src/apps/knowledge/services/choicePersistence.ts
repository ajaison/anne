import { supabase } from './supabase';
import { saveChoice } from './choiceReview';

export class MissingChoiceMigration extends Error {}

export const sendChoice: Parameters<typeof saveChoice>[0] = async attempt => {
  const { data, error } = await supabase.rpc('save_choice_review', { attempt });
  if (error?.code === 'PGRST202') {
    throw new MissingChoiceMigration('Run 20261005_java_reviews.sql in Supabase, then retry this answer.');
  }
  if (error) throw new Error(error.code === '21000'
    ? 'Multiple decks, concepts or cards match. Check for duplicates in this Java project.'
    : error.message);
  return data;
};
