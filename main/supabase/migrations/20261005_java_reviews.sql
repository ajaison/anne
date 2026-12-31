-- Run after 20261004_concept_tracking.sql. Existing grants and RLS still apply.
begin;
alter table public.cards add column if not exists learning_order integer;
alter table public.concepts add column if not exists learning_order integer;

create or replace function public.save_choice_review(attempt jsonb)
returns jsonb language plpgsql security invoker set search_path = pg_catalog, public as $$
declare
  lesson jsonb := attempt->'lesson';
  topic jsonb := attempt->'topic';
  q jsonb := attempt->'question';
  project uuid := (attempt->>'project')::uuid;
  prefix text := project::text || ':java-foundations-v1:';
  target uuid := (attempt->>'card_id')::uuid;
  review_id uuid := (attempt->>'id')::uuid;
  answered timestamptz := (attempt->>'created_at')::timestamptz;
  right_answer boolean := (attempt->>'correct')::boolean;
  expected jsonb := attempt->'expected';
  stats jsonb := attempt->'stats';
  d public.decks%rowtype;
  c public.concepts%rowtype;
  item public.cards%rowtype;
  history public.review_history%rowtype;
begin
  if right_answer is null or answered is null or review_id is null then
    raise exception 'Incomplete choice review';
  end if;
  if q is not null then
    -- Coordinate on-demand imports with the SQL curriculum seeds.
    perform pg_advisory_xact_lock(20261004, 12);
    if not exists (select from public.projects p where p.id = project and
      regexp_replace(lower(p.name),'[^a-z0-9]+','','g') in ('java','java21','java27','javafundamentals'))
    then raise exception 'Choose a visible Java project'; end if;
    target := md5(prefix || 'card:' || (topic->>'id') || ':' || (lesson->>'key') || ':' || (q->>'key'))::uuid;
    -- A scalar subquery rejects ambiguous aliases instead of picking a deck.
    select * into d from public.decks where id = (
      select x.id from public.decks x where x.project_id = project and exists (
        select from jsonb_array_elements_text(topic->'names') n(name)
        where regexp_replace(lower(x.name),'[^a-z0-9]+','','g') =
              regexp_replace(lower(n.name),'[^a-z0-9]+','','g')));
    if d.id is null then
      insert into public.decks(id,project_id,name,description)
      values(md5(prefix || 'topic:' || (topic->>'id'))::uuid,project,topic->>'title',topic->>'objective')
      returning * into d;
    end if;
    select * into item from public.cards where id = target;
    if item.id is null then
      -- Also recognise an identical question imported manually.
      select * into item from public.cards where id = (
        select x.id from public.cards x where x.deck_id = d.id and x.question = q->>'question');
      if item.id is not null then target := item.id; end if;
    end if;
    if item.id is null then
      select * into c from public.concepts where id = (
        select x.id from public.concepts x where x.deck_id = d.id and
        (x.id = md5(d.id::text || ':java-foundations-v1:concept:' || (lesson->>'key'))::uuid
         or lower(trim(x.title)) = lower(trim(lesson->>'title'))));
      if c.id is null then
        insert into public.concepts(id,deck_id,title,objective,learning_order)
        values(md5(d.id::text || ':java-foundations-v1:concept:' || (lesson->>'key'))::uuid,
          d.id,lesson->>'title',lesson->>'objective',(lesson->>'learning_order')::integer)
        returning * into c;
      end if;
      insert into public.cards(id,deck_id,concept_id,question,answer,card_type,distractors,
        is_code,learning_order,interval,ease_factor,repetitions,next_review)
      values(target,d.id,c.id,q->>'question',
        (q->>'correct_option') || E'\n\n' || (q->>'explanation') || E'\n\nSource: [Official Java 27 reference](' || (q->>'source') || ').',
        'multiple_choice',array(select jsonb_array_elements_text(q->'distractors')),
        (q->>'is_code')::boolean,(q->>'learning_order')::integer,0,2.5,0,now());
    end if;
  end if;

  select * into strict item from public.cards where id = target for update;
  if item.card_type is distinct from 'multiple_choice' or item.concept_id is null or
     (q is not null and (item.deck_id <> d.id or item.question is distinct from (q->>'question')
      or trim(split_part(item.answer,E'\n\n',1)) is distinct from trim(q->>'correct_option'))) or
     (q is null and item.concept_id is distinct from (attempt->>'concept_id')::uuid)
  then raise exception 'This question has changed. Check the card in its deck.'; end if;
  select * into strict c from public.concepts where id = item.concept_id and deck_id = item.deck_id;
  select * into strict d from public.decks where id = item.deck_id;

  select * into history from public.review_history where id = review_id;
  if found then
    if history.card_id is distinct from target or history.correct is distinct from right_answer
       or history.created_at is distinct from answered or history.study_mode is distinct from 'multiple_choice'
    then raise exception 'Review ID already in use'; end if;
  else
    -- Recalculate with the shared client scheduler if another device advanced this card.
    if item.repetitions is distinct from (expected->>'repetitions')::integer
      or item.interval is distinct from (expected->>'interval')::integer
      or item.ease_factor is distinct from (expected->>'ease_factor')::numeric
      or (expected->>'next_review' is not null and item.next_review is distinct from (expected->>'next_review')::timestamptz)
    then return jsonb_build_object('refresh',item); end if;
    -- Late retries still contribute evidence but must not rewind a later review.
    if not exists(select from public.review_history r where r.card_id = target and r.created_at > answered) then
      update public.cards set interval = (stats->>'interval')::integer,
        repetitions = (stats->>'repetitions')::integer, ease_factor = (stats->>'ease_factor')::numeric,
        next_review = (stats->>'next_review')::timestamptz
      where id = target returning * into strict item;
    end if;
    history.rating := case when right_answer then 'good' else 'again' end;
    insert into public.review_history(id,card_id,exercise_id,concept_id,study_mode,correct,first_attempt,rating,created_at)
    values(review_id,target,target,item.concept_id,'multiple_choice',right_answer,true,
      history.rating,answered) returning * into history;
  end if;
  return jsonb_build_object('deck',d,'concept',c,'card',item,'review',history);
end;
$$;
revoke all on function public.save_choice_review(jsonb) from public;
grant execute on function public.save_choice_review(jsonb) to anon, authenticated;
notify pgrst, 'reload schema';
commit;
