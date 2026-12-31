# Methods and scope

Open /knowledge/java?topic=methods. The cumulative source is cards/pathways/java_methods.json.
It preserves all nine original identities from java_core_3_15.json. Use this pack in
place of the starter Methods topic when counting or presenting local questions.

| Lesson key | Count | Question keys in teaching order |
| --- | ---: | --- |
| parameters | 10 | parts, argument, empty, return, invoke, call, nested, arity, scope, var |
| return-paths | 10 | void, guard, fall, abrupt, discard, constant, narrow, unbox, finally, unreachable |
| scope-blocks | 11 | where, outer, sibling, overlap, field, loop, assigned, self, pattern, capture, final-branches |
| receivers | 10 | receiver, separate, shared, static-context, null-call, null-static, override, hiding, super, private |
| evaluation | 10 | first, trace, post, pre, unused, abrupt, null-target, saved-target, exception-target, unboxing |
| passing | 12 | rule, ref, copy, array, replace, mutate, repair, swap, final, boxed, alias, defensive |
| overloads | 15 | meaning, signature, exact, static-type, short, constant, wide, box-object, two-step, specific, ambiguous, cast, dispatch, varargs, erasure |
| varargs-arrays | 11 | syntax, length, sum, array, elements, duplicate, one-null, null-array, primitive-array, empty-overload, reference-array |
| recursion | 11 | definition, base, trace, count, unwind, product, postfix, odd, branches, stack, empty-array |

## Practice milestones

- 13 January. Start with parameters, returns and scope. Write a fee method that rejects negative quantities, charges 3 below five items and charges zero for five or more. Test -1, 0, 4 and 5.
- 16 January. Rebuild the method from memory. Trace the evaluation lesson and passing lesson. Write one method that edits a slot and one that rebinds its array. Explain the difference before running either.
- 20 January. Compare instance and static calls. Try overloads taking int, long, Integer and int varargs. Predict the selected method for 1, 1L, an Integer variable, null and no arguments.
- 23 January. Compare a recursive array sum with a loop, including an empty array. Explain what each active call retains. Revisit any missed rules with changed inputs.

Use the dates as checkpoints. Resume unfinished cards in later sessions. Additional depth can cover generic inference with lambdas, access across packages, checked exceptions on overrides, bridge methods and polymorphic recursion in the relevant later topics. Recheck independent application after a week and a month.

## Validation and scheduled review

The 100 questions comprise 91 additions and 9 reused cards. JDK 25.0.2 with
--release 21 verified 58 outputs, 16 compile failures and 3 runtime exceptions.
The 23 remaining choices cover rules and repairs. Each card carries an official
Java 27 reference. JDK 27 execution and live SQL import remain pending.

From main, run `node scripts/build-java-core-seed.mjs --methods` to regenerate
supabase/seeds/java_methods.sql. With concept tracking installed, run that
file in full in Supabase SQL Editor if scheduled reviews are desired. The
java-foundations-v1 namespace is unchanged. Expect 9 concepts and 100 cards
on an empty topic or 6 new concepts and 91 new cards over the complete starter.
Existing content, schedules and history are preserved. Rerunning should insert
zero cards. Set requested_project_id for multiple Java projects. Local practice
works independently and browser attempts do not transfer into scheduled history.
