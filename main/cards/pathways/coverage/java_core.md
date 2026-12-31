# Java practice plan

Start at /knowledge/java. Choose any lesson and press Next Question after feedback to record a local attempt. Schedule time at /progress. Local attempts stay in this browser. The normal Java pathway uses separate scheduled review history. Use the 10-minute preview for unfamiliar imported material and the 15-minute pathway review for due work.

## Flexible weekly plan

Keep the existing four hours. Plan two frontend hours, one Java hour and one flexible review or workplace hour. If Java needs extra time, use the flexible hour to work through a second lesson or retry a program with changed requirements. Only book the current week in the calendar.

In a Java hour spend 15 minutes on scheduled review, 20 on a lesson, 20 on an independent exercise and 5 logging time, a mistake and the next question. On a phone, trace a changed input and explain your prediction. Save actual coding for a keyboard. If no reviews are due, revisit last week's exercise from memory.

## Sequence and remaining depth

Use each row as a milestone. Repeat sessions until you can explain a changed example on a later day. Move forward when ready and revisit gaps after a week and a month. The app does not automatically assess these milestones.

| Topic | Independent check | Next questions to author |
| --- | --- | --- |
| Types | Calculate totals in cents and handle overflow | Introductory ordering, literals, masks, conversions |
| Control flow | Route requests with guards and switch | Repair loops, switch dominance and exhaustiveness |
| Methods | Test a fee boundary with three inputs | Scope, recursion, overload ambiguity, varargs |
| Arrays | Copy a grid without sharing rows | Range copying, array equality, enhanced for |
| Strings | Normalize a title with Unicode text | Text blocks, regex escaping, locale and formatting |
| Classes | Inject a fake stock lookup | Composition, access, constructors, enums, sealed types |
| Exceptions | Keep the cause of a bad input | Multi-catch, rethrow, nested resource failures |
| Generics | Copy subtypes into a parent list | Capture, generic factories, raw types and heap pollution |
| Collections | Deduplicate and sort requests by id | Complexity, iterators, concurrent mutation, map APIs |
| Lambdas | Compose filters and formatters | Ambiguous overloads, bound references, primitive interfaces |
| Streams | Group open requests and handle empty inputs | Flattening, parallel reduction, collector contracts |
| Date and time | Keep a local reminder across a clock change | Overlaps, gaps, injected clocks and formatting |
| I/O | Read UTF-8 records and close on failure | Partial reads, file traversal, links and atomic moves |
| Concurrency | Test concurrent stock updates without sleeps | Locks, cancellation, virtual threads, memory model |
| JVM | Find a path retaining completed requests | Bytecode, class loaders, heap dumps, profiling |

Combine these exercises into an equipment request service. First calculate a fee and reject invalid inputs. Then inject an inventory interface and test a fake implementation. Finally load requests from a file, group them, and test concurrent updates. Use unseen inputs for the final walkthrough. Track independent coding separately from quiz scores.

## Authoring and import

The first two topics use their earlier sources. The new pack cards/pathways/java_core_3_15.json has 13 topics, three concepts per topic and three questions per concept. The pack itself records the stable keys, objectives, order, tasks and references. Keep the java-foundations-v1 UUID namespace for later expansions. All 13 topics are introductory. Extend Methods first, then Arrays, while revisiting the earlier gaps. Audit modules, annotations and reflection separately before claiming language-wide coverage.

From main, regenerate with `node scripts/build-java-core-seed.mjs`. Run `node --experimental-strip-types --test tests/java-core.test.mjs` and `node scripts/verify-java-foundations.mjs --pack=cards/pathways/java_core_3_15.json` with JDK 27. The local baseline used JDK 25.0.2 with --baseline-release=21 for 54 runnable examples. The remaining 63 are conceptual or diagnostic choices.

To enable scheduled reviews for the new questions later, run all of supabase/seeds/java_core_3_15.sql in Supabase SQL Editor with concept tracking installed. Choose requested_project_id if several Java projects exist. Expect up to 13 new decks, 39 concepts and 117 cards. Repeating the import should add zero. The transaction adds missing learning_order columns and inserts new records, preserving existing positions, edits and history. Refresh the Java pathway and check Methods and scope for three new lessons. Database execution and learner acceptance are pending.
