-- Anne Java topics 3–15. Requires concept tracking. Run the entire file.
-- Existing content, schedules and history are preserved. See requested_project_id below.
BEGIN;
SELECT pg_advisory_xact_lock(20261004, 12);
ALTER TABLE public.cards ADD COLUMN IF NOT EXISTS learning_order integer;
ALTER TABLE public.concepts ADD COLUMN IF NOT EXISTS learning_order integer;
DO $seed$
DECLARE
  -- Leave NULL to find/create the single Java project. If several exist, paste
  -- the desired project UUID here, e.g. '...'::uuid, and run the whole script.
  requested_project_id uuid := NULL;
  v_project_id uuid;
  v_topic_id uuid;
  v_concept_id uuid;
  v_card_id uuid;
  seeded_id uuid;
  matches integer;
  affected integer;
  decks_added integer := 0;
  concepts_added integer := 0;
  cards_added integer := 0;
  topic jsonb;
  concept jsonb;
  card jsonb;
  pack jsonb := $java_pack$
{
  "id": "java-core-3-15-v1",
  "version": 1,
  "java_release": 27,
  "preview_features": false,
  "topics": [
    {
      "key": "methods",
      "concepts": [
        {
          "key": "parameters",
          "title": "Parameters and return values",
          "objective": "Trace a call from arguments to its result.",
          "cards": [
            {
              "key": "return",
              "question": "A method header gives the result type before the name. Which declares a method that takes one int and returns twice its value?",
              "correct_option": "int twice(int n) { return n * 2; }",
              "distractors": [
                "void twice(int n) { return n * 2; }",
                "int twice(n) { return n * 2; }",
                "int twice(int n) { n *= 2; }"
              ],
              "explanation": "The parameter needs a type and the method must return an int. A void method cannot return a value, and updating the parameter alone returns nothing.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-8.html#jls-8.4",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 1010
            },
            {
              "key": "call",
              "question": "What is printed?\n\n```java\nclass Fees { int net(int price, int off) { return price - off; } }\nSystem.out.print(new Fees().net(8, 3));\n```",
              "correct_option": "5",
              "distractors": [
                "-5",
                "11",
                "8"
              ],
              "explanation": "Arguments bind by position. The expression subtracts 3 from 8, without reversing, adding or ignoring the discount.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1020
            },
            {
              "key": "scope",
              "question": "An int named fee is declared inside an if block. You need to return it after the block, with zero when the condition is false. Which repair works?",
              "correct_option": "Declare fee = 0 before the if and assign inside",
              "distractors": [
                "Mark the inner fee final",
                "Declare fee before the if and only assign inside",
                "Declare a second fee without a value after the if"
              ],
              "explanation": "An outer initialized variable is visible and assigned on both paths. Final does not extend scope, and either uninitialized alternative leaves a possible read before assignment.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-16.html#jls-16",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 1030
            }
          ],
          "learning_order": 1000
        },
        {
          "key": "passing",
          "title": "Copies and mutations",
          "objective": "Separate parameter reassignment from shared object edits.",
          "cards": [
            {
              "key": "copy",
              "question": "What is printed?\n\n```java\nclass Tax { void add(int x) { x += 2; } }\nint bill = 5;\nnew Tax().add(bill);\nSystem.out.print(bill);\n```",
              "correct_option": "5",
              "distractors": [
                "7",
                "2",
                "0"
              ],
              "explanation": "The method changes a copy to 7. It neither writes 2 nor resets the caller’s variable.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.5",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 2010
            },
            {
              "key": "mutate",
              "question": "What is printed?\n\n```java\nclass Box { int n = 1; }\nclass Edit { void set(Box b) { b.n = 4; b = new Box(); b.n = 8; } }\nBox x = new Box(); new Edit().set(x);\nSystem.out.print(x.n);\n```",
              "correct_option": "4",
              "distractors": [
                "1",
                "8",
                "0"
              ],
              "explanation": "The first write reaches the original box. Reassigning the copied reference sends the second write to a new box. Neither the initializer nor the default survives the first write.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.5",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 2020
            },
            {
              "key": "repair",
              "question": "A method replaces its local parameter with a new immutable value. How can the caller reliably keep that replacement?",
              "correct_option": "Return the new value and assign the call result",
              "distractors": [
                "Mark the parameter final and reassign it",
                "Rename the parameter to match the caller",
                "Return the new value but discard the result"
              ],
              "explanation": "A returned value must be used to update the caller. A matching name creates no link, final prevents reassignment, and discarding the result loses it.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.5",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 2030
            }
          ],
          "learning_order": 2000
        },
        {
          "key": "overloads",
          "title": "Overload selection",
          "objective": "Choose among fixed, boxed and variable arguments.",
          "cards": [
            {
              "key": "signature",
              "question": "A class already has int find(int id). Which additional declaration gives a distinct overload?",
              "correct_option": "int find(long id)",
              "distractors": [
                "long find(int id)",
                "int find(int key)",
                "static int find(int id)"
              ],
              "explanation": "Changing the parameter type changes the signature. The result type, parameter name and static modifier do not distinguish overloads.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-8.html#jls-8.4.2",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 3010
            },
            {
              "key": "wide",
              "question": "What is printed?\n\n```java\nclass Pick { String f(long n){ return \"long\"; } String f(Integer n){ return \"box\"; } }\nSystem.out.print(new Pick().f(3));\n```",
              "correct_option": "long",
              "distractors": [
                "box",
                "3",
                "Compilation fails"
              ],
              "explanation": "The int literal widens to long in the strict phase. Boxing is considered later. Only the chosen method’s string is printed.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.2",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3020
            },
            {
              "key": "varargs",
              "question": "What is printed?\n\n```java\nclass Pick { int f(Object n){ return 1; } int f(int... n){ return 2; } }\nSystem.out.print(new Pick().f(3));\n```",
              "correct_option": "1",
              "distractors": [
                "2",
                "3",
                "Compilation fails"
              ],
              "explanation": "Boxing to Integer followed by widening to Object works before variable arity is considered. A single int is not an int array, and neither method returns the argument.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.2",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3030
            }
          ],
          "learning_order": 3000
        }
      ],
      "title": "Methods and scope",
      "aliases": [
        "Methods",
        "Methods & Scope"
      ],
      "objective": "Understand parameters, return values, overloading, scope and pass-by-value."
    },
    {
      "key": "arrays",
      "concepts": [
        {
          "key": "indices",
          "title": "Creation and indexing",
          "objective": "Read and update fixed-length arrays.",
          "cards": [
            {
              "key": "create",
              "question": "Which expression creates an int array with exactly three slots initially containing zero?",
              "correct_option": "new int[3]",
              "distractors": [
                "new int[]{3}",
                "new int(3)",
                "new Integer[3]"
              ],
              "explanation": "Brackets give the length. The initializer holds one 3, parentheses are invalid and Integer slots initially hold null.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.10.1",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 1010
            },
            {
              "key": "index",
              "question": "What is printed?\n\n```java\nint[] scores = {6, 4, 9};\nscores[1]++;\nSystem.out.print(scores[scores.length - 2]);\n```",
              "correct_option": "5",
              "distractors": [
                "4",
                "7",
                "9"
              ],
              "explanation": "Length three minus two selects index one. The middle score rose from 4 to 5. Neither end was incremented.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-10.html#jls-10",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1020
            },
            {
              "key": "last",
              "question": "Which loop condition visits every index exactly once from i = 0 with i++ even for an empty array a?",
              "correct_option": "i < a.length",
              "distractors": [
                "i <= a.length",
                "i < a.length - 1",
                "i <= a.length + 1"
              ],
              "explanation": "The last legal index is length minus one. Strict comparison with length handles zero. The shorter limit skips the last item and both inclusive limits overrun.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-10.html#jls-10.4",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 1030
            }
          ],
          "learning_order": 1000
        },
        {
          "key": "copying",
          "title": "References and nested arrays",
          "objective": "Predict what remains shared after copying.",
          "cards": [
            {
              "key": "alias",
              "question": "What is printed?\n\n```java\nint[] a = {2}; int[] b = a;\nb[0] = 7;\nSystem.out.print(a[0]);\n```",
              "correct_option": "7",
              "distractors": [
                "2",
                "0",
                "9"
              ],
              "explanation": "Both names refer to one array. Assignment replaces 2 with 7 without adding or clearing it.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-10.html#jls-10.2",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 2010
            },
            {
              "key": "clone",
              "question": "What is printed?\n\n```java\nint[][] a = {{2},{3}}; int[][] b = a.clone();\nb[0][0] = 7; b[1] = new int[]{8};\nSystem.out.print(a[0][0] + \" \" + a[1][0]);\n```",
              "correct_option": "7 3",
              "distractors": [
                "2 3",
                "7 8",
                "2 8"
              ],
              "explanation": "The outer clone still shares the first row, so 7 is visible. Replacing the second row only changes the clone’s slot, leaving 3.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-10.html#jls-10.7",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 2020
            },
            {
              "key": "ragged",
              "question": "A non-null int[][] has non-null rows of different lengths. What bounds each inner loop for row r?",
              "correct_option": "grid[r].length",
              "distractors": [
                "grid.length",
                "grid[0].length",
                "grid.length - 1"
              ],
              "explanation": "Each row is a separate array. Outer length counts rows, subtracting one gives a row index, and row zero need not match row r.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-10.html#jls-10.6",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 2030
            }
          ],
          "learning_order": 2000
        },
        {
          "key": "stores",
          "title": "Array store checks",
          "objective": "Distinguish the declared view from the runtime array type.",
          "cards": [
            {
              "key": "view",
              "question": "Which declaration lets an Object array reference point to an array created for String elements?",
              "correct_option": "Object[] a = new String[2];",
              "distractors": [
                "String[] a = new Object[2];",
                "Object[] a = new int[2];",
                "String[] a = new CharSequence[2];"
              ],
              "explanation": "String is an Object. The reverse and the CharSequence narrowing are unsafe. A primitive array is an Object but is not an Object array.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-4.html#jls-4.10.3",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 3010
            },
            {
              "key": "store",
              "question": "Given Object[] a = new String[1], what happens at a[0] = 42;?",
              "correct_option": "ArrayStoreException",
              "distractors": [
                "ClassCastException",
                "Compilation fails",
                "The slot holds an Integer"
              ],
              "explanation": "Boxing makes the assignment legal through Object[]. The actual String array rejects the Integer on write, before any read or cast.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-10.html#jls-10.5",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 3020
            },
            {
              "key": "null",
              "question": "What is printed?\n\n```java\nObject[] a = new String[]{\"red\"};\na[0] = null;\nSystem.out.print(a.length + \" \" + a[0]);\n```",
              "correct_option": "1 null",
              "distractors": [
                "0 null",
                "1 red",
                "ArrayStoreException"
              ],
              "explanation": "Null is valid for a reference component. The assignment replaces red without removing the slot or shrinking the array.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-10.html#jls-10.5",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3030
            }
          ],
          "learning_order": 3000
        }
      ],
      "title": "Arrays",
      "aliases": [
        "Arrays"
      ],
      "objective": "Use array types, indexing, multidimensional arrays and covariance safely."
    },
    {
      "key": "strings",
      "concepts": [
        {
          "key": "immutable",
          "title": "Text and identity",
          "objective": "Compare text independently of reference identity.",
          "cards": [
            {
              "key": "compare",
              "question": "Which call checks whether a possibly null String status contains exactly the text OPEN, with case significant?",
              "correct_option": "\"OPEN\".equals(status)",
              "distractors": [
                "status.equals(\"OPEN\")",
                "\"OPEN\".equalsIgnoreCase(status)",
                "status == \"OPEN\""
              ],
              "explanation": "Calling equals on the constant handles null. The reversed receiver may throw, ignoring case broadens the match, and == compares references.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/lang/String.html",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 1010
            },
            {
              "key": "trim",
              "question": "What is printed?\n\n```java\nString s = \" Java \";\ns.trim();\nSystem.out.print(s.length());\n```",
              "correct_option": "6",
              "distractors": [
                "4",
                "5",
                "0"
              ],
              "explanation": "Strings are immutable. Discarding the trimmed result keeps both spaces, so four letters plus two spaces remain.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/lang/String.html",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1020
            },
            {
              "key": "pool",
              "question": "What is printed?\n\n```java\nString a = \"cat\"; String b = new String(a);\nSystem.out.print((a == b) + \" \" + a.equals(b));\n```",
              "correct_option": "false true",
              "distractors": [
                "true true",
                "true false",
                "false false"
              ],
              "explanation": "Construction gives a distinct object despite the pooled literal. Its contents match, so only the value comparison succeeds.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.21.3",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1030
            }
          ],
          "learning_order": 1000
        },
        {
          "key": "positions",
          "title": "Ranges and Unicode",
          "objective": "Use exclusive end positions and count code points.",
          "cards": [
            {
              "key": "slice",
              "question": "What is printed?\n\n```java\nSystem.out.print(\"ticket\".substring(1, 4));\n```",
              "correct_option": "ick",
              "distractors": [
                "icke",
                "tic",
                "ck"
              ],
              "explanation": "Index one is i. The end excludes index four, so exactly three characters are selected. Starting at zero or including e changes the result.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/lang/String.html",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 2010
            },
            {
              "key": "unicode",
              "question": "What is printed?\n\n```java\nString s = \"A😀\";\nSystem.out.print(s.length() + \" \" + s.codePointCount(0, s.length()));\n```",
              "correct_option": "3 2",
              "distractors": [
                "2 2",
                "3 3",
                "2 3"
              ],
              "explanation": "A occupies one UTF-16 unit and the supplementary character occupies two. Together they form two code points. Length counts units.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/lang/String.html",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 2020
            },
            {
              "key": "missing",
              "question": "A filename may lack a dot. What should you test before taking substring(0, i) where i is lastIndexOf('.') and a leading dot is valid?",
              "correct_option": "i >= 0",
              "distractors": [
                "i > 0",
                "i != 0",
                "i < name.length()"
              ],
              "explanation": "Missing returns minus one. A positive-only check rejects zero, while both other tests allow minus one through.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/lang/String.html",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 2030
            }
          ],
          "learning_order": 2000
        },
        {
          "key": "builders",
          "title": "Building text",
          "objective": "Distinguish a mutable builder from an immutable snapshot.",
          "cards": [
            {
              "key": "append",
              "question": "What is printed?\n\n```java\nStringBuilder b = new StringBuilder(\"A\");\nb.append(2).append(3);\nSystem.out.print(b);\n```",
              "correct_option": "A23",
              "distractors": [
                "A5",
                "A",
                "23"
              ],
              "explanation": "Both calls append digits in order to the original builder. No numeric addition or replacement happens.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/lang/StringBuilder.html",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3010
            },
            {
              "key": "snapshot",
              "question": "What is printed?\n\n```java\nStringBuilder b = new StringBuilder(\"hi\");\nString s = b.toString(); b.reverse();\nSystem.out.print(s + \"/\" + b);\n```",
              "correct_option": "hi/ih",
              "distractors": [
                "ih/ih",
                "hi/hi",
                "ih/hi"
              ],
              "explanation": "The string captures hi before reversal. Only the builder reverses, so the two views diverge.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/lang/StringBuilder.html",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3020
            },
            {
              "key": "capacity",
              "question": "You want to reserve space for 80 characters in an empty builder without inserting content. Which works?",
              "correct_option": "new StringBuilder(80)",
              "distractors": [
                "new StringBuilder(\"80\")",
                "new StringBuilder().append(80)",
                "new StringBuilder().repeat(' ', 80)"
              ],
              "explanation": "The integer constructor sets initial capacity with length zero. The string and append alternatives add digits, and repeat adds spaces.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/lang/StringBuilder.html",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 3030
            }
          ],
          "learning_order": 3000
        }
      ],
      "title": "Strings and text",
      "aliases": [
        "Strings",
        "Strings & String Pool",
        "Strings and String Pool"
      ],
      "objective": "Understand immutability, string equality, the string pool and text handling."
    },
    {
      "key": "objects",
      "concepts": [
        {
          "key": "construction",
          "title": "Constructors and dependencies",
          "objective": "Create valid objects with explicit dependencies.",
          "cards": [
            {
              "key": "constructor",
              "question": "Inside class Order, which declaration is a constructor that accepts an int?",
              "correct_option": "Order(int id) { }",
              "distractors": [
                "void Order(int id) { }",
                "int Order(int id) { return id; }",
                "Order() { }"
              ],
              "explanation": "A constructor has the class name and no result type. Both typed declarations are methods. The empty constructor takes no arguments.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-8.html#jls-8.8",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 1010
            },
            {
              "key": "shadow",
              "question": "What is printed?\n\n```java\nclass Order { int id; Order(int id) { id = id; } }\nSystem.out.print(new Order(7).id);\n```",
              "correct_option": "0",
              "distractors": [
                "7",
                "null",
                "Compilation fails"
              ],
              "explanation": "Both names refer to the parameter. The primitive field keeps its default zero. Use this.id = id to assign it.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-6.html#jls-6.4.1",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1020
            },
            {
              "key": "inject",
              "question": "A service requires a Clock supplied by tests or production. Which constructor assignment preserves the caller’s clock in a final instance field named clock?",
              "correct_option": "this.clock = clock;",
              "distractors": [
                "clock = clock;",
                "this.clock = Clock.systemUTC();",
                "this.clock = null;"
              ],
              "explanation": "The explicit receiver selects the field. Self-assignment leaves it uninitialized. A system clock or null discards the supplied dependency.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-8.html#jls-8.3.1.2",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 1030
            }
          ],
          "learning_order": 1000
        },
        {
          "key": "dispatch",
          "title": "Interfaces and overriding",
          "objective": "Predict which implementation runs.",
          "cards": [
            {
              "key": "contract",
              "question": "An interface has the abstract method int count(). Which concrete implementation satisfies it in a public class?",
              "correct_option": "public int count() { return 1; }",
              "distractors": [
                "int count() { return 1; }",
                "public long count() { return 1; }",
                "public int count(int n) { return n; }"
              ],
              "explanation": "The method must be public and match the parameter list and int result. Reduced access, a different primitive result and an extra parameter all fail.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-9.html#jls-9.4",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 2010
            },
            {
              "key": "override",
              "question": "What is printed?\n\n```java\nclass Base { int cost(){return 2;} }\nclass Sale extends Base { int cost(){return 1;} }\nBase item = new Sale(); System.out.print(item.cost());\n```",
              "correct_option": "1",
              "distractors": [
                "2",
                "3",
                "Compilation fails"
              ],
              "explanation": "Overridden instance methods dispatch on the runtime class. Sale replaces the base behavior without adding the two values.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.4",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 2020
            },
            {
              "key": "field",
              "question": "What is printed?\n\n```java\nclass A { int x = 2; } class B extends A { int x = 8; }\nA a = new B(); System.out.print(a.x);\n```",
              "correct_option": "2",
              "distractors": [
                "8",
                "10",
                "Compilation fails"
              ],
              "explanation": "Fields are selected from the declared type A. The hidden B field is separate, neither combined nor dynamically dispatched.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.11.1",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 2030
            }
          ],
          "learning_order": 2000
        },
        {
          "key": "data",
          "title": "Records, enums and sealed types",
          "objective": "Model values, fixed choices and restricted hierarchies.",
          "cards": [
            {
              "key": "record",
              "question": "Outside the declaring class of `record Item(int units) {}`, which generated call reads the units of item?",
              "correct_option": "item.units()",
              "distractors": [
                "item.getUnits()",
                "item.units",
                "Item.units()"
              ],
              "explanation": "The public instance accessor uses the component name. The field is private, there is no generated bean getter and the accessor is not static.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-8.html#jls-8.10.3",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 3010
            },
            {
              "key": "equality",
              "question": "What is printed?\n\n```java\nrecord Code(String s) {}\nCode x = new Code(\"A\"), y = new Code(\"A\");\nSystem.out.print(x.equals(y) + \" \" + (x == y));\n```",
              "correct_option": "true false",
              "distractors": [
                "true true",
                "false true",
                "false false"
              ],
              "explanation": "The generated equality compares matching component values within this record type. Two new objects still have different identities.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-8.html#jls-8.10",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3020
            },
            {
              "key": "model",
              "question": "A result must be either a success with an id or a failure with a reason. Which design restricts the direct implementations and gives each its own payload type?",
              "correct_option": "A sealed interface permitting two records",
              "distractors": [
                "An open interface with two known records",
                "An enum with two constants and no fields",
                "A record containing two nullable strings"
              ],
              "explanation": "Sealing limits direct implementations and records express each payload. An open interface permits more cases, empty constants lack payloads and nullable pairs admit contradictory states.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-9.html#jls-9.1.4",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 3030
            }
          ],
          "learning_order": 3000
        }
      ],
      "title": "Classes and interfaces",
      "aliases": [
        "OOP",
        "Object Oriented Programming",
        "Classes & Interfaces"
      ],
      "objective": "Reason about object construction, inheritance, polymorphism, interfaces and access control."
    },
    {
      "key": "exceptions",
      "concepts": [
        {
          "key": "checked",
          "title": "Checked and unchecked failures",
          "objective": "Choose a method’s error contract.",
          "cards": [
            {
              "key": "handle",
              "question": "A call can throw IOException. Which pair of actions can satisfy the checked exception rule?",
              "correct_option": "Catch it or declare it with throws",
              "distractors": [
                "Log before calling or use finally",
                "Return null or mark the method final",
                "Add a comment or test the input"
              ],
              "explanation": "A matching catch handles the exception. A throws clause delegates handling. Logging, cleanup, modifiers and validation leave the compiler’s checked obligation unchanged.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-11.html#jls-11.2",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 1010
            },
            {
              "key": "unchecked",
              "question": "Which can escape a method without a throws declaration or a catch block under ordinary Java exception checking?",
              "correct_option": "IllegalArgumentException",
              "distractors": [
                "IOException",
                "SQLException",
                "ReflectiveOperationException"
              ],
              "explanation": "IllegalArgumentException extends RuntimeException. The other three are checked exception types.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-11.html#jls-11.1.1",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 1020
            },
            {
              "key": "cause",
              "question": "You translate an IOException named ex to IllegalStateException. Which expression keeps both a custom message and the original cause?",
              "correct_option": "new IllegalStateException(\"Read failed\", ex)",
              "distractors": [
                "new IllegalStateException(ex.getMessage())",
                "new IllegalStateException(\"Read failed\")",
                "new IllegalStateException(ex.toString())"
              ],
              "explanation": "The two-argument constructor stores the Throwable and context. Each string-only form loses the chain even when it copies the original text.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/lang/IllegalStateException.html",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 1030
            }
          ],
          "learning_order": 1000
        },
        {
          "key": "handlers",
          "title": "Catch order and finally",
          "objective": "Trace normal and abrupt completion.",
          "cards": [
            {
              "key": "catch",
              "question": "What is printed?\n\n```java\ntry { Integer.parseInt(\"x\"); System.out.print(\"A\"); }\ncatch (NumberFormatException e) { System.out.print(\"B\"); }\nfinally { System.out.print(\"C\"); }\n```",
              "correct_option": "BC",
              "distractors": [
                "ABC",
                "AC",
                "CB"
              ],
              "explanation": "Parsing fails before A. The matching catch prints B, then finally prints C. Cleanup follows the handler.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-14.html#jls-14.20",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 2010
            },
            {
              "key": "order",
              "question": "You need different messages for FileNotFoundException and other IOExceptions. In what order should the separate catches appear?",
              "correct_option": "FileNotFoundException then IOException",
              "distractors": [
                "IOException then FileNotFoundException",
                "Exception then IOException",
                "IOException then Exception only"
              ],
              "explanation": "The subclass must come first. Catching a superclass first makes a later subclass unreachable. A general IOException handler alone cannot separate the two by catch type.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-11.html#jls-11.2.3",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 2020
            },
            {
              "key": "finally",
              "question": "What is printed?\n\n```java\nclass Read { int run() { try { return 2; } finally { return 5; } } }\nSystem.out.print(new Read().run());\n```",
              "correct_option": "5",
              "distractors": [
                "2",
                "7",
                "Compilation fails"
              ],
              "explanation": "The return in finally replaces the pending return. It neither adds to nor preserves 2. This compiles but can also hide failures.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-14.html#jls-14.20.2",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 2030
            }
          ],
          "learning_order": 2000
        },
        {
          "key": "closing",
          "title": "Automatic cleanup",
          "objective": "Trace closing order and suppressed failures.",
          "cards": [
            {
              "key": "resource",
              "question": "What type contract makes an object eligible as a try-with-resources resource?",
              "correct_option": "AutoCloseable",
              "distractors": [
                "Runnable",
                "Serializable",
                "Flushable"
              ],
              "explanation": "AutoCloseable declares close. Running, serializing or flushing does not guarantee that method.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-14.html#jls-14.20.3",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 3010
            },
            {
              "key": "reverse",
              "question": "What is printed?\n\n```java\nclass R implements AutoCloseable { String s; R(String s){this.s=s;} public void close(){System.out.print(s);} }\ntry(R a = new R(\"A\"); R b = new R(\"B\")){System.out.print(\"X\");}\n```",
              "correct_option": "XBA",
              "distractors": [
                "XAB",
                "ABX",
                "BAX"
              ],
              "explanation": "Both resources open before the body. The body prints X and then the resources close in reverse declaration order.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-14.html#jls-14.20.3",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3020
            },
            {
              "key": "suppressed",
              "question": "The body throws A and the sole resource throws a different exception B on close. With ordinary suppression enabled, what reaches the caller?",
              "correct_option": "A with B suppressed",
              "distractors": [
                "B with A suppressed",
                "A with B as its cause",
                "B alone"
              ],
              "explanation": "The body failure remains primary. The closing failure is available through getSuppressed, separate from the causal chain.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-14.html#jls-14.20.3",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 3030
            }
          ],
          "learning_order": 3000
        }
      ],
      "title": "Exceptions",
      "aliases": [
        "Exception Handling"
      ],
      "objective": "Distinguish checked/unchecked exceptions and understand propagation and finally."
    },
    {
      "key": "generics",
      "concepts": [
        {
          "key": "parameters",
          "title": "Type parameters",
          "objective": "Connect declared type arguments with safe reads.",
          "cards": [
            {
              "key": "generic",
              "question": "Which type describes a List whose element type is String?",
              "correct_option": "List<String>",
              "distractors": [
                "List<String[]>",
                "List<?>",
                "List<Object>"
              ],
              "explanation": "The argument fixes the element type. Arrays hold groups of strings, a wildcard hides the type and Object admits unrelated values.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-4.html#jls-4.5",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 1010
            },
            {
              "key": "method",
              "question": "Which static method declares its own T and returns T in a non-generic class?",
              "correct_option": "static <T> T id(T x) { return x; }",
              "distractors": [
                "static T <T> id(T x) { return x; }",
                "static T id(T x) { return x; }",
                "static <T> Object id(T x) { return x; }"
              ],
              "explanation": "Method type parameters precede the result type. Omitting the declaration leaves T unknown. An Object result loses the typed return contract.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-8.html#jls-8.4.4",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 1020
            },
            {
              "key": "invariant",
              "question": "Why can’t `List<Integer>` be passed as `List<Number>`?",
              "correct_option": "The receiver could add a Double",
              "distractors": [
                "Integer does not extend Number",
                "Integer is a primitive type",
                "All lists are immutable"
              ],
              "explanation": "Integer is a Number reference type, but mutable lists can accept writes. Allowing a Number view would permit unrelated numeric subtypes.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-4.html#jls-4.10.2",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 1030
            }
          ],
          "learning_order": 1000
        },
        {
          "key": "wildcards",
          "title": "Reading and writing wildcards",
          "objective": "Select upper and lower bounds for transfers.",
          "cards": [
            {
              "key": "read",
              "question": "What is the most specific guaranteed static result assignable from get(0) on `List<? extends Number>`?",
              "correct_option": "Number",
              "distractors": [
                "Integer",
                "Double",
                "Long"
              ],
              "explanation": "The element has some unknown subtype of Number. Each concrete option assumes a narrower type than the bound guarantees.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-4.html#jls-4.5.1",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 2010
            },
            {
              "key": "write",
              "question": "A mutable `List<? super Integer>` accepts which value without a cast through that reference?",
              "correct_option": "Integer.valueOf(4)",
              "distractors": [
                "Long.valueOf(4)",
                "Double.valueOf(4)",
                "new Object()"
              ],
              "explanation": "The actual element type might be Integer. Integer is safe for all eligible targets, while siblings and Object are too broad.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-4.html#jls-4.5.1",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 2020
            },
            {
              "key": "copy",
              "question": "For a method copying values of T between lists, which signature allows both narrower inputs and wider outputs?",
              "correct_option": "List<? extends T> in, List<? super T> out",
              "distractors": [
                "List<? super T> in, List<? extends T> out",
                "List<T> in, List<T> out",
                "List<?> in, List<?> out"
              ],
              "explanation": "The source produces T and the destination accepts T. Reversing the bounds loses both guarantees, exact lists restrict variance and unrelated wildcards cannot promise a safe transfer.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-4.html#jls-4.5.1",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 2030
            }
          ],
          "learning_order": 2000
        },
        {
          "key": "erasure",
          "title": "Erasure and runtime checks",
          "objective": "Recognize which type details remain at runtime.",
          "cards": [
            {
              "key": "erase",
              "question": "What is the erasure of T in a declaration with T extends Number & `Comparable<T>`?",
              "correct_option": "Number",
              "distractors": [
                "Object",
                "Comparable",
                "Integer"
              ],
              "explanation": "The leftmost bound supplies the erasure. Object would apply to an unbounded variable. Later bounds and possible concrete arguments do not replace it.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-4.html#jls-4.6",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 3010
            },
            {
              "key": "clash",
              "question": "Why do void save(`List<String>` x) and void save(`List<Integer>` x) clash in the same class?",
              "correct_option": "Both erase to save(List)",
              "distractors": [
                "Both return void",
                "Both use the same parameter name",
                "Neither declares a checked exception"
              ],
              "explanation": "Erasure removes both type arguments. Return types, parameter names and throws declarations cannot distinguish these signatures.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-8.html#jls-8.4.2",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 3020
            },
            {
              "key": "runtime",
              "question": "For Object x, which check can determine whether it holds some List without claiming a concrete element type?",
              "correct_option": "x instanceof List<?>",
              "distractors": [
                "x instanceof List<String>",
                "x instanceof List<Integer>",
                "x instanceof List<Object>"
              ],
              "explanation": "An unbounded wildcard list is reifiable. An Object reference carries no static evidence for any of the three specific element types.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-4.html#jls-4.7",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 3030
            }
          ],
          "learning_order": 3000
        }
      ],
      "title": "Generics",
      "aliases": [
        "Generics"
      ],
      "objective": "Use type parameters, bounds and wildcards; reason about variance and erasure."
    },
    {
      "key": "collections",
      "concepts": [
        {
          "key": "choices",
          "title": "Lists, sets and maps",
          "objective": "Choose a collection by its contract.",
          "cards": [
            {
              "key": "list",
              "question": "Which interface models an indexed sequence in which repeated entries are allowed?",
              "correct_option": "List",
              "distractors": [
                "Set",
                "Map",
                "SortedSet"
              ],
              "explanation": "List provides positional access and permits duplicates. Both set types enforce uniqueness. Map associates keys with values.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/util/List.html",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 1010
            },
            {
              "key": "set",
              "question": "What is printed?\n\n```java\nvar tags = new java.util.HashSet<String>();\ntags.add(\"red\"); System.out.print(tags.add(\"red\") + \" \" + tags.size());\n```",
              "correct_option": "false 1",
              "distractors": [
                "true 1",
                "false 2",
                "true 2"
              ],
              "explanation": "Adding an equal string leaves the set unchanged. The result reports no change and the size stays one.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/util/HashSet.html",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1020
            },
            {
              "key": "map",
              "question": "What is printed?\n\n```java\nvar m = new java.util.HashMap<String,Integer>();\nm.put(\"a\", 2); System.out.print(m.put(\"a\", 7) + \" \" + m.size());\n```",
              "correct_option": "2 1",
              "distractors": [
                "7 1",
                "2 2",
                "7 2"
              ],
              "explanation": "Put returns the previous value 2. The key already exists so replacing its value does not increase size.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/util/Map.html",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1030
            }
          ],
          "learning_order": 1000
        },
        {
          "key": "keys",
          "title": "Equality, hashing and ordering",
          "objective": "Protect key lookup and comparison contracts.",
          "cards": [
            {
              "key": "hash",
              "question": "Two non-null objects are equal according to equals. Which requirement follows for their hash codes at that point?",
              "correct_option": "They must match",
              "distractors": [
                "They must differ",
                "They must both be zero",
                "They must match identity hash codes"
              ],
              "explanation": "Equal objects need equal hashes. The actual number is unconstrained and need not come from identity.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/lang/Object.html",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 2010
            },
            {
              "key": "mutable",
              "question": "A key uses its mutable code field for both equality and hashing. How can a lookup remain reliable when that code changes?",
              "correct_option": "Use an immutable snapshot of the code as key",
              "distractors": [
                "Increase the initial capacity",
                "Synchronize the map only",
                "Use the same mutated reference for lookup"
              ],
              "explanation": "A stable key preserves the original hash and equality. Capacity and locking do not repair a changed hash, and even the same instance can land in a different bucket.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/util/Map.html",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 2020
            },
            {
              "key": "compare",
              "question": "What is printed?\n\n```java\nvar s = new java.util.TreeSet<String>(java.util.Comparator.comparingInt(String::length));\ns.add(\"ab\"); s.add(\"cd\"); System.out.print(s.size());\n```",
              "correct_option": "1",
              "distractors": [
                "2",
                "0",
                "ClassCastException"
              ],
              "explanation": "The comparator returns zero for equal lengths. The tree treats the second string as equivalent, even though the contents differ. The supplied comparator handles both strings.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/util/TreeSet.html",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 2030
            }
          ],
          "learning_order": 2000
        },
        {
          "key": "mutation",
          "title": "Views and snapshots",
          "objective": "Choose when a change should remain visible.",
          "cards": [
            {
              "key": "fixed",
              "question": "What is printed?\n\n```java\nString[] a = {\"a\",\"b\"};\nvar v = java.util.Arrays.asList(a); v.set(0,\"x\");\nSystem.out.print(a[0]);\n```",
              "correct_option": "x",
              "distractors": [
                "a",
                "UnsupportedOperationException",
                "IndexOutOfBoundsException"
              ],
              "explanation": "The fixed-size view shares storage. Replacement at valid index zero works. Structural additions would fail.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/util/Arrays.html",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3010
            },
            {
              "key": "freeze",
              "question": "What is printed?\n\n```java\nvar a = new java.util.ArrayList<>(java.util.List.of(1));\nvar b = java.util.List.copyOf(a); a.add(2);\nSystem.out.print(b);\n```",
              "correct_option": "[1]",
              "distractors": [
                "[1, 2]",
                "[2]",
                "UnsupportedOperationException"
              ],
              "explanation": "The copy is an unmodifiable snapshot. Adding to the mutable source succeeds and neither replaces nor extends the copy.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/util/List.html",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3020
            },
            {
              "key": "remove",
              "question": "What is printed?\n\n```java\nvar ids = new java.util.ArrayList<>(java.util.List.of(1, 8, 2));\nids.remove(1); System.out.print(ids);\n```",
              "correct_option": "[1, 2]",
              "distractors": [
                "[8, 2]",
                "[1, 8]",
                "[1, 8, 2]"
              ],
              "explanation": "An int selects the index overload. Index one holds 8. To remove the value 1, pass Integer.valueOf(1).",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/util/List.html",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3030
            }
          ],
          "learning_order": 3000
        }
      ],
      "title": "Collections",
      "aliases": [
        "Collections",
        "Java Collections",
        "Collections Framework"
      ],
      "objective": "Choose and use lists, sets and maps; understand equality, hashing, iteration and mutation."
    },
    {
      "key": "lambdas",
      "concepts": [
        {
          "key": "targets",
          "title": "Functional interfaces",
          "objective": "Match a lambda to the operation it represents.",
          "cards": [
            {
              "key": "predicate",
              "question": "Which functional interface is designed to test a String and return a primitive boolean?",
              "correct_option": "Predicate<String>",
              "distractors": [
                "Consumer<String>",
                "Supplier<String>",
                "UnaryOperator<String>"
              ],
              "explanation": "A predicate tests one input. A consumer has no result, a supplier has no input and a unary operator returns the input type.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/util/function/Predicate.html",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 1010
            },
            {
              "key": "apply",
              "question": "What is printed?\n\n```java\njava.util.function.IntUnaryOperator fee = x -> x + 3;\nSystem.out.print(fee.applyAsInt(4));\n```",
              "correct_option": "7",
              "distractors": [
                "4",
                "3",
                "12"
              ],
              "explanation": "The call binds x to 4 and adds 3. Neither operand alone nor multiplication matches the expression.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/util/function/IntUnaryOperator.html",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1020
            },
            {
              "key": "target",
              "question": "Which local declaration supplies a target type for a one-argument lambda without a cast? Assume java.util.function imports.",
              "correct_option": "IntUnaryOperator f = n -> n + 1;",
              "distractors": [
                "var f = n -> n + 1;",
                "Object f = n -> n + 1;",
                "IntSupplier f = n -> n + 1;"
              ],
              "explanation": "A lambda needs a compatible functional interface. var supplies no target, Object has no functional method and a supplier accepts no argument.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.27.3",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 1030
            }
          ],
          "learning_order": 1000
        },
        {
          "key": "capture",
          "title": "Capture and method references",
          "objective": "Distinguish a stable binding from mutable state.",
          "cards": [
            {
              "key": "bound",
              "question": "What is printed?\n\n```java\nString prefix = \"ID-\";\njava.util.function.Function<String,String> label = prefix::concat;\nSystem.out.print(label.apply(\"4\"));\n```",
              "correct_option": "ID-4",
              "distractors": [
                "4ID-",
                "ID-",
                "4"
              ],
              "explanation": "The reference binds the receiver prefix. The argument is appended to it, preserving both values in that order.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.13",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 2010
            },
            {
              "key": "capture",
              "question": "A lambda reads a local int limit. A later limit++ causes compilation to fail. How can it retain the old value while the outer variable changes?",
              "correct_option": "Capture a separate final int copy",
              "distractors": [
                "Declare limit final and still increment it",
                "Move the increment into the lambda",
                "Use ++limit after creating the lambda"
              ],
              "explanation": "Captured locals must remain effectively final. A snapshot stays stable while either increment form, inside or outside, writes the original.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.27.2",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 2020
            },
            {
              "key": "object",
              "question": "What is printed?\n\n```java\nStringBuilder b = new StringBuilder(\"a\");\njava.util.function.Supplier<String> read = b::toString;\nb.append(\"b\"); System.out.print(read.get());\n```",
              "correct_option": "ab",
              "distractors": [
                "a",
                "b",
                "Compilation fails"
              ],
              "explanation": "The receiver is bound immediately, but toString runs at get. Appending changes that same object without rebinding the local variable.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.13.3",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 2030
            }
          ],
          "learning_order": 2000
        },
        {
          "key": "compose",
          "title": "Composing functions",
          "objective": "Trace operation order and short circuiting.",
          "cards": [
            {
              "key": "after",
              "question": "What is printed?\n\n```java\njava.util.function.Function<Integer,Integer> add = x -> x+1;\nSystem.out.print(add.andThen(x -> x*2).apply(3));\n```",
              "correct_option": "8",
              "distractors": [
                "7",
                "6",
                "4"
              ],
              "explanation": "andThen applies add first, giving 4, and doubles that result. Reversing gives 7 and stopping early gives 4 or 6.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/util/function/Function.html",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3010
            },
            {
              "key": "before",
              "question": "What is printed?\n\n```java\njava.util.function.Function<Integer,Integer> square = x -> x*x;\nSystem.out.print(square.compose((Integer x) -> x-1).apply(4));\n```",
              "correct_option": "9",
              "distractors": [
                "15",
                "16",
                "3"
              ],
              "explanation": "compose runs the supplied function first. Subtracting one gives 3, then squaring gives 9. Reversing gives 15.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/util/function/Function.html",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3020
            },
            {
              "key": "guard",
              "question": "What is printed?\n\n```java\njava.util.function.Predicate<String> present = s -> s != null;\nSystem.out.print(present.and(s -> !s.isEmpty()).test(null));\n```",
              "correct_option": "false",
              "distractors": [
                "true",
                "NullPointerException",
                "Compilation fails"
              ],
              "explanation": "The first predicate accepts null as input and returns false. The second test is skipped so there is no dereference.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/util/function/Predicate.html",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3030
            }
          ],
          "learning_order": 3000
        }
      ],
      "title": "Lambdas and functional interfaces",
      "aliases": [
        "Lambdas",
        "Functional Interfaces"
      ],
      "objective": "Understand functional interfaces, lambda capture and method references."
    },
    {
      "key": "streams",
      "concepts": [
        {
          "key": "pipeline",
          "title": "Lazy pipelines",
          "objective": "Trace source, intermediate steps and terminal operations.",
          "cards": [
            {
              "key": "filter",
              "question": "Which stream operation keeps only elements passing a predicate?",
              "correct_option": "filter",
              "distractors": [
                "map",
                "sorted",
                "count"
              ],
              "explanation": "Filter tests membership. Map transforms elements, sorted reorders them and count returns a number.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/util/stream/Stream.html",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 1010
            },
            {
              "key": "lazy",
              "question": "What is printed?\n\n```java\nvar s = java.util.stream.Stream.of(1,2).map(n -> { System.out.print(n); return n+1; });\nSystem.out.print(\"end\");\n```",
              "correct_option": "end",
              "distractors": [
                "12end",
                "23end",
                "end12"
              ],
              "explanation": "Building a pipeline does not traverse it. No terminal operation requests elements, so neither input nor transformed values print.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/util/stream/Stream.html",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1020
            },
            {
              "key": "order",
              "question": "What is printed?\n\n```java\nvar s = java.util.stream.Stream.of(1,2,3,4);\nSystem.out.print(s.limit(2).filter(n -> n%2==0).toList());\n```",
              "correct_option": "[2]",
              "distractors": [
                "[2, 4]",
                "[1, 2]",
                "[4]"
              ],
              "explanation": "Limit first keeps 1 and 2, then filtering removes 1. Reversing the steps would also keep 4.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/util/stream/Stream.html",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1030
            }
          ],
          "learning_order": 1000
        },
        {
          "key": "reductions",
          "title": "Reduction and absence",
          "objective": "Choose an identity and manage empty streams.",
          "cards": [
            {
              "key": "sum",
              "question": "What is printed?\n\n```java\nSystem.out.print(java.util.stream.Stream.of(2,3,4).reduce(0, Integer::sum));\n```",
              "correct_option": "9",
              "distractors": [
                "24",
                "0",
                "4"
              ],
              "explanation": "Reduction starts at zero and adds every number. It neither multiplies nor returns just the seed or last item.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/util/stream/Stream.html",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 2010
            },
            {
              "key": "empty",
              "question": "What is printed?\n\n```java\nvar x = java.util.stream.Stream.<String>empty().findFirst();\nSystem.out.print(x.orElse(\"none\"));\n```",
              "correct_option": "none",
              "distractors": [
                "null",
                "Optional.empty",
                "NoSuchElementException"
              ],
              "explanation": "findFirst returns an empty Optional. orElse extracts the supplied fallback, avoiding a throwing get and printing the string itself.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/util/Optional.html",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 2020
            },
            {
              "key": "parallel",
              "question": "Which starting value is a valid two-sided identity for integer multiplication in parallel reduce?",
              "correct_option": "1",
              "distractors": [
                "0",
                "-1",
                "2"
              ],
              "explanation": "Each partition can begin with the identity. One leaves any factor unchanged. Zero erases the product, minus one changes its sign and two scales it.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/util/stream/Stream.html",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 2030
            }
          ],
          "learning_order": 2000
        },
        {
          "key": "collect",
          "title": "Collecting results",
          "objective": "Group values and handle duplicate keys.",
          "cards": [
            {
              "key": "group",
              "question": "What is printed?\n\n```java\nvar groups = java.util.stream.Stream.of(\"a\",\"to\",\"b\").collect(java.util.stream.Collectors.groupingBy(String::length));\nSystem.out.print(groups.get(1));\n```",
              "correct_option": "[a, b]",
              "distractors": [
                "[to]",
                "[a]",
                "2"
              ],
              "explanation": "The key is length, not index. Both one-letter strings enter the same list in encounter order. No counting collector was supplied.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/util/stream/Collectors.html",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3010
            },
            {
              "key": "merge",
              "question": "What is printed?\n\n```java\nvar m = java.util.stream.Stream.of(\"a\",\"b\",\"cc\").collect(java.util.stream.Collectors.toMap(String::length, s -> 1, Integer::sum));\nSystem.out.print(m.get(1));\n```",
              "correct_option": "2",
              "distractors": [
                "1",
                "3",
                "IllegalStateException"
              ],
              "explanation": "Two strings produce key one. The merge function adds their ones. The longer string has another key and the collision is handled.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/util/stream/Collectors.html",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3020
            },
            {
              "key": "mutable",
              "question": "A caller must append to a stream result. Which expression guarantees a mutable ArrayList given the usual imports?",
              "correct_option": "s.collect(Collectors.toCollection(ArrayList::new))",
              "distractors": [
                "s.toList()",
                "s.collect(Collectors.toList())",
                "s.collect(Collectors.toUnmodifiableList())"
              ],
              "explanation": "An explicit factory requests ArrayList. Stream.toList and toUnmodifiableList forbid changes. Collectors.toList makes no mutability guarantee.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/util/stream/Collectors.html",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 3030
            }
          ],
          "learning_order": 3000
        }
      ],
      "title": "Streams",
      "aliases": [
        "Streams",
        "Stream API"
      ],
      "objective": "Reason about lazy pipelines, terminal operations, collectors and side effects."
    },
    {
      "key": "date-time",
      "concepts": [
        {
          "key": "dates",
          "title": "Calendar dates",
          "objective": "Choose a date type and handle month boundaries.",
          "cards": [
            {
              "key": "birthday",
              "question": "A form stores a birth date with no time or zone. Which type represents just that information?",
              "correct_option": "LocalDate",
              "distractors": [
                "Instant",
                "LocalDateTime",
                "ZonedDateTime"
              ],
              "explanation": "A LocalDate carries year, month and day. An instant fixes a timeline point and both date-time choices add a time.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/time/LocalDate.html",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 1010
            },
            {
              "key": "immutable",
              "question": "What is printed?\n\n```java\nvar d = java.time.LocalDate.of(2024, 2, 28);\nd.plusDays(1); System.out.print(d);\n```",
              "correct_option": "2024-02-28",
              "distractors": [
                "2024-02-29",
                "2024-03-01",
                "DateTimeException"
              ],
              "explanation": "The date is valid and immutable. The call returns leap day but discards it, leaving the original date intact.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/time/LocalDate.html",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1020
            },
            {
              "key": "month",
              "question": "What is printed?\n\n```java\nSystem.out.print(java.time.LocalDate.of(2024,1,31).plusMonths(1));\n```",
              "correct_option": "2024-02-29",
              "distractors": [
                "2024-02-28",
                "2024-03-02",
                "DateTimeException"
              ],
              "explanation": "The target month has 29 days in this leap year. Month addition adjusts to its final valid day instead of overflowing into March or throwing.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/time/LocalDate.html",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1030
            }
          ],
          "learning_order": 1000
        },
        {
          "key": "elapsed",
          "title": "Elapsed time and instants",
          "objective": "Compute absolute intervals without local clock assumptions.",
          "cards": [
            {
              "key": "elapsed",
              "question": "Which type models a timeout measured in seconds and nanoseconds?",
              "correct_option": "Duration",
              "distractors": [
                "Period",
                "LocalTime",
                "Instant"
              ],
              "explanation": "Duration measures elapsed time. Period uses calendar units, LocalTime gives a clock reading and Instant denotes a point.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/time/Duration.html",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 2010
            },
            {
              "key": "seconds",
              "question": "What is printed?\n\n```java\nvar start = java.time.Instant.EPOCH;\nSystem.out.print(java.time.Duration.between(start, start.plusSeconds(125)).toMinutes());\n```",
              "correct_option": "2",
              "distractors": [
                "5",
                "125",
                "3"
              ],
              "explanation": "125 seconds contains two complete minutes and five seconds. toMinutes returns whole minutes without rounding up.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/time/Duration.html",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 2020
            },
            {
              "key": "reverse",
              "question": "What is printed?\n\n```java\nvar t = java.time.Instant.EPOCH;\nSystem.out.print(java.time.Duration.between(t.plusSeconds(8), t).getSeconds());\n```",
              "correct_option": "-8",
              "distractors": [
                "8",
                "0",
                "IllegalArgumentException"
              ],
              "explanation": "The end precedes the start. A duration may be negative and is neither clamped nor converted to an absolute value.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/time/Duration.html",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 2030
            }
          ],
          "learning_order": 2000
        },
        {
          "key": "zones",
          "title": "Clock changes and zones",
          "objective": "Explain the difference between local days and elapsed hours.",
          "cards": [
            {
              "key": "zone",
              "question": "Which zone choice preserves London’s regional clock rules for a future appointment?",
              "correct_option": "ZoneId.of(\"Europe/London\")",
              "distractors": [
                "ZoneOffset.UTC",
                "ZoneOffset.ofHours(1)",
                "ZoneId.of(\"UTC\")"
              ],
              "explanation": "The region selects London’s rules for the appointment date. Both UTC choices fix zero and the positive offset fixes one hour year round.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/time/ZoneId.html",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 3010
            },
            {
              "key": "spring",
              "question": "What is printed?\n\n```java\nvar t = java.time.ZonedDateTime.parse(\"2024-03-30T12:00Z[Europe/London]\");\nSystem.out.print(t.plusDays(1).getHour() + \" \" + t.plusHours(24).getHour());\n```",
              "correct_option": "12 13",
              "distractors": [
                "12 12",
                "13 13",
                "13 12"
              ],
              "explanation": "London moved forward an hour that night. A calendar day keeps noon, whereas 24 elapsed hours lands at 13:00.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/time/ZonedDateTime.html",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3020
            },
            {
              "key": "instant",
              "question": "What is printed?\n\n```java\nvar t = java.time.ZonedDateTime.parse(\"2024-06-01T10:00+02:00\");\nSystem.out.print(t.withZoneSameInstant(java.time.ZoneOffset.UTC).getHour());\n```",
              "correct_option": "8",
              "distractors": [
                "10",
                "12",
                "2"
              ],
              "explanation": "At an offset two hours ahead, 10:00 corresponds to 08:00 UTC. Keeping the instant requires subtracting the offset, not preserving the clock reading.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/time/ZonedDateTime.html",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3030
            }
          ],
          "learning_order": 3000
        }
      ],
      "title": "Date and time",
      "aliases": [
        "Date & Time",
        "Date Time API"
      ],
      "objective": "Choose date/time types and reason about durations, periods and time zones."
    },
    {
      "key": "io",
      "concepts": [
        {
          "key": "paths",
          "title": "Paths and resolution",
          "objective": "Compose paths without assuming files already exist.",
          "cards": [
            {
              "key": "resolve",
              "question": "Which method combines a directory Path base with a relative child named report.txt?",
              "correct_option": "base.resolve(\"report.txt\")",
              "distractors": [
                "base.resolveSibling(\"report.txt\")",
                "base.getParent()",
                "base.getFileName()"
              ],
              "explanation": "Resolve appends a relative child. Sibling resolution uses the parent. The getters only extract existing parts.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/nio/file/Path.html",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 1010
            },
            {
              "key": "normal",
              "question": "What is printed?\n\n```java\nvar p = java.nio.file.Path.of(\"data\",\"tmp\",\"..\",\"log\").normalize();\nSystem.out.print(p.getNameCount());\n```",
              "correct_option": "2",
              "distractors": [
                "4",
                "3",
                "1"
              ],
              "explanation": "Normalization cancels tmp with the parent step. Data and log remain as two names. No filesystem lookup is needed.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/nio/file/Path.html",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1020
            },
            {
              "key": "exist",
              "question": "Which operation requires the path to identify an existing file or directory at resolution time?",
              "correct_option": "toRealPath()",
              "distractors": [
                "normalize()",
                "getNameCount()",
                "resolve(\"child\")"
              ],
              "explanation": "A real path is resolved against the filesystem. Normalizing, counting names and composing a child operate on path structure alone.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/nio/file/Path.html",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 1030
            }
          ],
          "learning_order": 1000
        },
        {
          "key": "reading",
          "title": "Reading bytes and text",
          "objective": "Distinguish valid data from end of input.",
          "cards": [
            {
              "key": "byte",
              "question": "What does a no-argument InputStream.read() return when no bytes remain at end of stream?",
              "correct_option": "-1",
              "distractors": [
                "0",
                "255",
                "null"
              ],
              "explanation": "The method returns an int. Zero and 255 are valid unsigned bytes. Null cannot represent a primitive result.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/io/InputStream.html",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 2010
            },
            {
              "key": "unsigned",
              "question": "What is printed?\n\n```java\nvar in = new java.io.ByteArrayInputStream(new byte[]{(byte)255});\nSystem.out.print(in.read() + \" \" + in.read());\n```",
              "correct_option": "255 -1",
              "distractors": [
                "-1 -1",
                "255 0",
                "-1 255"
              ],
              "explanation": "The stored bits become unsigned 255 on the first read. Only the second read signals end of input.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/io/InputStream.html",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 2020
            },
            {
              "key": "line",
              "question": "What is printed?\n\n```java\nvar r = new java.io.BufferedReader(new java.io.StringReader(\"\\n\"));\nSystem.out.print(r.readLine().length() + \" \" + r.readLine());\n```",
              "correct_option": "0 null",
              "distractors": [
                "1 null",
                "0 0",
                "NullPointerException"
              ],
              "explanation": "The newline terminates an empty line and is omitted from the returned string. Only the next read returns null.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/io/BufferedReader.html",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 2030
            }
          ],
          "learning_order": 2000
        },
        {
          "key": "files",
          "title": "File lifetime and encoding",
          "objective": "Pick an appropriate file API and close lazy streams.",
          "cards": [
            {
              "key": "text",
              "question": "Which method reads a small UTF-8 text file directly into a single String by default?",
              "correct_option": "Files.readString(path)",
              "distractors": [
                "Files.readAllBytes(path)",
                "Files.readAllLines(path)",
                "Files.lines(path)"
              ],
              "explanation": "readString decodes UTF-8. The other results are a byte array, a list of lines and a lazy stream respectively.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/nio/file/Files.html",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 3010
            },
            {
              "key": "large",
              "question": "Which approach processes a large text file line by line and closes the file even if processing throws?",
              "correct_option": "Use Files.lines in try-with-resources",
              "distractors": [
                "Use Files.readAllLines before iteration",
                "Use Files.lines and rely on forEach to close it",
                "Use Files.readString and split it"
              ],
              "explanation": "The stream is lazy and needs closing. Terminal operations do not promise closure, while the list and string load the whole file.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/nio/file/Files.html",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 3020
            },
            {
              "key": "create",
              "question": "Which single write option requests failure if a file already exists, avoiding a separate existence check?",
              "correct_option": "CREATE_NEW",
              "distractors": [
                "CREATE",
                "TRUNCATE_EXISTING",
                "APPEND"
              ],
              "explanation": "CREATE_NEW combines the existence check and creation atomically. CREATE allows reuse, truncation clears existing content and append writes at the end.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/nio/file/StandardOpenOption.html",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 3030
            }
          ],
          "learning_order": 3000
        }
      ],
      "title": "I/O and resource management",
      "aliases": [
        "IO",
        "I/O",
        "Files and I/O"
      ],
      "objective": "Work with files and streams and close resources reliably."
    },
    {
      "key": "concurrency",
      "concepts": [
        {
          "key": "threads",
          "title": "Starting and joining",
          "objective": "Control thread lifecycle without guessing timing.",
          "cards": [
            {
              "key": "start",
              "question": "Which call schedules a newly constructed platform Thread t to execute independently?",
              "correct_option": "t.start()",
              "distractors": [
                "t.run()",
                "t.join()",
                "t.interrupt()"
              ],
              "explanation": "Start initiates execution. Calling run directly executes the ordinary platform thread task on the caller. Join waits and interrupt signals.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/lang/Thread.html",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 1010
            },
            {
              "key": "join",
              "question": "What is printed?\n\n```java\nThread t = new Thread(() -> System.out.print(\"A\"));\nt.start(); t.join(); System.out.print(\"B\");\n```",
              "correct_option": "AB",
              "distractors": [
                "BA",
                "Either AB or BA",
                "B only"
              ],
              "explanation": "A successful join waits for termination. The worker finishes printing A before the caller prints B.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/lang/Thread.html",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1020
            },
            {
              "key": "again",
              "question": "What happens if start() is called again on a Thread after it has finished?",
              "correct_option": "IllegalThreadStateException",
              "distractors": [
                "The task runs again",
                "The call is ignored",
                "InterruptedException"
              ],
              "explanation": "A thread can be started only once. Termination does not reset it and starting again is a lifecycle error, unrelated to interruption.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/lang/Thread.html",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 1030
            }
          ],
          "learning_order": 1000
        },
        {
          "key": "atomic",
          "title": "Visibility and atomic updates",
          "objective": "Choose synchronization for read-modify-write operations.",
          "cards": [
            {
              "key": "visibility",
              "question": "A writer publishes a flag and a reader later reads that same volatile flag. What does volatile provide?",
              "correct_option": "A happens-before edge from write to subsequent read",
              "distractors": [
                "Mutual exclusion for all methods",
                "Atomicity of every increment",
                "A guarantee the reader runs immediately"
              ],
              "explanation": "The ordering rule provides visibility. It does not acquire a monitor, merge a read with a write or schedule another thread.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-17.html#jls-17.4.5",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 2010
            },
            {
              "key": "race",
              "question": "Two threads each increment a shared volatile int once from zero, then both are joined. Which final values are possible?",
              "correct_option": "1 or 2",
              "distractors": [
                "Only 2",
                "0 or 1",
                "Only 1"
              ],
              "explanation": "Both may read zero before either writes one. A serial execution produces two. After both joins at least one write is visible.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.14.2",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 2020
            },
            {
              "key": "atomic",
              "question": "What is printed?\n\n```java\nvar n = new java.util.concurrent.atomic.AtomicInteger(4);\nSystem.out.print(n.getAndIncrement() + \" \" + n.incrementAndGet());\n```",
              "correct_option": "4 6",
              "distractors": [
                "5 6",
                "4 5",
                "5 5"
              ],
              "explanation": "The first operation returns the old 4 and stores 5. The second increments again and returns the new 6.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/util/concurrent/atomic/AtomicInteger.html",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 2030
            }
          ],
          "learning_order": 2000
        },
        {
          "key": "futures",
          "title": "Tasks and futures",
          "objective": "Retrieve results and observe task failures.",
          "cards": [
            {
              "key": "submit",
              "question": "Which call on an ExecutorService returns a `Future<Integer>` for a `Callable<Integer>` named task?",
              "correct_option": "pool.submit(task)",
              "distractors": [
                "pool.execute(task)",
                "pool.shutdown()",
                "pool.awaitTermination(1, unit)"
              ],
              "explanation": "Submit wraps the callable result in a future. Execute expects Runnable and returns void. Shutdown and termination waiting manage lifecycle.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/util/concurrent/ExecutorService.html",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 3010
            },
            {
              "key": "failure",
              "question": "A submitted Callable throws an exception. With no cancellation or interruption, what does its Future.get() throw?",
              "correct_option": "ExecutionException",
              "distractors": [
                "CancellationException",
                "InterruptedException",
                "TimeoutException"
              ],
              "explanation": "ExecutionException wraps the task failure. Cancellation and interruption are separate outcomes, and untimed get has no timeout.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/util/concurrent/Future.html",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 3020
            },
            {
              "key": "compose",
              "question": "What is printed?\n\n```java\nvar f = java.util.concurrent.CompletableFuture.completedFuture(4);\nSystem.out.print(f.thenApply(x -> x + 2).join() + \" \" + f.join());\n```",
              "correct_option": "6 4",
              "distractors": [
                "6 6",
                "4 6",
                "4 4"
              ],
              "explanation": "thenApply produces a dependent result of 6. It leaves the original completed value at 4 and join retrieves each in expression order.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/util/concurrent/CompletableFuture.html",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3030
            }
          ],
          "learning_order": 3000
        }
      ],
      "title": "Concurrency",
      "aliases": [
        "Concurrency",
        "Multithreading"
      ],
      "objective": "Understand shared state, synchronization, executors and thread lifecycle."
    },
    {
      "key": "jvm",
      "concepts": [
        {
          "key": "frames",
          "title": "Stacks, frames and heap",
          "objective": "Distinguish per-call storage from shared objects in the JVM model.",
          "cards": [
            {
              "key": "frame",
              "question": "Which structure holds one invocation’s local variables and operand stack?",
              "correct_option": "A frame",
              "distractors": [
                "The heap",
                "A class file",
                "A thread’s program counter"
              ],
              "explanation": "Each invocation has a frame. The heap stores objects, the class file describes a class and the program counter tracks execution position.",
              "source": "https://docs.oracle.com/javase/specs/jvms/se27/html/jvms-2.html#jvms-2.6",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 1010
            },
            {
              "key": "heap",
              "question": "Two active methods hold references to one array. In the JVM abstract model where is that array allocated?",
              "correct_option": "On the shared heap",
              "distractors": [
                "Inside both operand stacks",
                "Inside the class file",
                "In a program counter"
              ],
              "explanation": "Arrays are heap objects. Multiple frames can hold references without duplicating the array. Neither bytecode files nor instruction counters store that array.",
              "source": "https://docs.oracle.com/javase/specs/jvms/se27/html/jvms-2.html#jvms-2.5.3",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 1020
            },
            {
              "key": "overflow",
              "question": "Recursive calls exhaust the allowed JVM stack for one thread. Which error describes that specific failure?",
              "correct_option": "StackOverflowError",
              "distractors": [
                "NoClassDefFoundError",
                "ClassFormatError",
                "ExceptionInInitializerError"
              ],
              "explanation": "Each nested invocation needs another frame. Exceeding the stack limit differs from missing classes, invalid class format or failing initialization.",
              "source": "https://docs.oracle.com/javase/specs/jvms/se27/html/jvms-2.html#jvms-2.5.2",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 1030
            }
          ],
          "learning_order": 1000
        },
        {
          "key": "loading",
          "title": "Loading and initialization",
          "objective": "Recognize what triggers static initialization.",
          "cards": [
            {
              "key": "active",
              "question": "Which use normally triggers initialization of an uninitialized concrete class C that declares static method run and constant static final int N = 3?",
              "correct_option": "C.run()",
              "distractors": [
                "Reading C.N",
                "Evaluating C.class",
                "Creating new C[3]"
              ],
              "explanation": "Calling the declared static method is active use. A compile-time constant, class literal and array allocation do not initialize C.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-12.html#jls-12.4.1",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 2010
            },
            {
              "key": "once",
              "question": "What is printed?\n\n```java\nclass Flag { static { System.out.print(\"I\"); } static int n = 3; }\nSystem.out.print(Flag.n); System.out.print(Flag.n);\n```",
              "correct_option": "I33",
              "distractors": [
                "I3I3",
                "33",
                "3I3"
              ],
              "explanation": "The first nonconstant field read initializes the class before printing 3. Further reads reuse the initialized class.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-12.html#jls-12.4.1",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 2020
            },
            {
              "key": "constant",
              "question": "What is printed?\n\n```java\nclass Flag { static { System.out.print(\"I\"); } static final int N = 3; }\nSystem.out.print(Flag.N);\n```",
              "correct_option": "3",
              "distractors": [
                "I3",
                "3I",
                "Compilation fails"
              ],
              "explanation": "N is a constant variable. Reading it does not trigger the static initializer, so I appears neither before nor after the digit.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-12.html#jls-12.4.1",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 2030
            }
          ],
          "learning_order": 2000
        },
        {
          "key": "reachability",
          "title": "Reachability and collection",
          "objective": "Diagnose retained objects and understand GC limits.",
          "cards": [
            {
              "key": "retain",
              "question": "A live application keeps every finished request in a strongly referenced static list. Why can memory use keep growing?",
              "correct_option": "The list still provides a path to each request",
              "distractors": [
                "GC never considers objects stored in lists",
                "Returning from a method pins every local",
                "All request objects become class metadata"
              ],
              "explanation": "The live list retains its entries. List elements can be collected when unreachable, expired frames do not retain every local and ordinary instances remain objects.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-12.html#jls-12.6.1",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 3010
            },
            {
              "key": "release",
              "question": "The only strong path to a completed request is a cache entry. Which change removes that path?",
              "correct_option": "Remove the entry from the cache",
              "distractors": [
                "Clear an unrelated local variable",
                "Increase the heap limit",
                "Call System.gc() while keeping the entry"
              ],
              "explanation": "Removing the entry breaks the stated path. A different reference, a larger heap and a collection request leave the cache link intact.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-12.html#jls-12.6.1",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 3020
            },
            {
              "key": "timing",
              "question": "What can a program assume immediately after System.gc() returns?",
              "correct_option": "Collection of a particular object is not guaranteed",
              "distractors": [
                "All unreachable objects have been freed",
                "The heap has been compacted",
                "Every weak reference has been cleared"
              ],
              "explanation": "The call requests collection effort. It provides no promise of complete reclamation, compaction or clearing every weak reference.",
              "source": "https://docs.oracle.com/en/java/javase/27/docs/api/java.base/java/lang/System.html",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 3030
            }
          ],
          "learning_order": 3000
        }
      ],
      "title": "JVM and memory",
      "aliases": [
        "JVM",
        "JVM & Memory",
        "Memory Management"
      ],
      "objective": "Understand runtime execution, allocation, garbage collection and debugging tools."
    }
  ]
}
$java_pack$::jsonb;
BEGIN
  -- The lock covers this pack's setup across simultaneous SQL runs, including
  -- project creation. It does not lock unrelated ordinary app authoring.
  PERFORM pg_advisory_xact_lock(20261004, 12);
  IF requested_project_id IS NOT NULL THEN
    SELECT p.id INTO v_project_id FROM public.projects p WHERE p.id = requested_project_id
      AND regexp_replace(lower(trim(p.name)), '[^a-z0-9]+', '', 'g') IN ('java', 'java21', 'java27', 'javafundamentals');
    IF v_project_id IS NULL THEN RAISE EXCEPTION 'The requested Java project UUID was not found or its name is not recognized by the pathway.'; END IF;
  ELSE
    SELECT count(*) INTO matches FROM public.projects p
      WHERE regexp_replace(lower(trim(p.name)), '[^a-z0-9]+', '', 'g') IN ('java', 'java21', 'java27', 'javafundamentals');
    IF matches > 1 THEN RAISE EXCEPTION 'Several Java projects exist. Set requested_project_id near the top of this seed.'; END IF;
    SELECT p.id INTO v_project_id FROM public.projects p
      WHERE regexp_replace(lower(trim(p.name)), '[^a-z0-9]+', '', 'g') IN ('java', 'java21', 'java27', 'javafundamentals');
    IF v_project_id IS NULL THEN
      INSERT INTO public.projects (id, name, description)
        VALUES (gen_random_uuid(), 'Java', 'Java learning pathway: concepts, practice and spaced repetition.')
        RETURNING id INTO v_project_id;
    END IF;
  END IF;

  FOR topic IN SELECT value FROM jsonb_array_elements(pack->'topics') LOOP
    seeded_id := md5(v_project_id::text || ':java-foundations-v1:topic:' || (topic->>'key'))::uuid;
    IF EXISTS (SELECT 1 FROM public.decks d WHERE d.id = seeded_id AND d.project_id <> v_project_id) THEN
      RAISE EXCEPTION 'The seeded topic was moved to another project. No changes were committed.';
    END IF;
    IF EXISTS (
      SELECT 1 FROM public.cards q JOIN public.decks d ON d.id = q.deck_id
      WHERE d.project_id <> v_project_id AND EXISTS (
        SELECT 1 FROM jsonb_array_elements(topic->'concepts') group_item,
          jsonb_array_elements_text(COALESCE(group_item->'identity_card_keys','[]'::jsonb) ||
            (SELECT jsonb_agg(item->>'key') FROM jsonb_array_elements(group_item->'cards') item)) item(key)
        WHERE q.id = md5(v_project_id::text || ':java-foundations-v1:card:' ||
          (topic->>'key') || ':' || (group_item->>'key') || ':' || item.key)::uuid
      )
    ) THEN RAISE EXCEPTION 'Known questions were moved outside the selected project. No changes were committed.'; END IF;
    -- Prefer a previously seeded ID so a name edit does not create a duplicate.
    SELECT d.id INTO v_topic_id FROM public.decks d WHERE d.id = seeded_id AND d.project_id = v_project_id;
    IF v_topic_id IS NULL THEN
      -- Recover an adopted deck after a rename using known starter/batch IDs.
      SELECT count(DISTINCT q.deck_id) INTO matches FROM public.cards q
      JOIN public.decks d ON d.id = q.deck_id AND d.project_id = v_project_id
      WHERE EXISTS (
        SELECT 1 FROM jsonb_array_elements(topic->'concepts') group_item,
          jsonb_array_elements_text(COALESCE(group_item->'identity_card_keys','[]'::jsonb) ||
            (SELECT jsonb_agg(item->>'key') FROM jsonb_array_elements(group_item->'cards') item)) item(key)
        WHERE q.id = md5(v_project_id::text || ':java-foundations-v1:card:' ||
          (topic->>'key') || ':' || (group_item->>'key') || ':' || item.key)::uuid
      );
      IF matches > 1 THEN RAISE EXCEPTION 'Known topic questions are spread over multiple decks. Resolve manually; no data was changed.'; END IF;
      IF matches = 1 THEN
        SELECT DISTINCT q.deck_id INTO v_topic_id FROM public.cards q
        JOIN public.decks d ON d.id = q.deck_id AND d.project_id = v_project_id
        WHERE EXISTS (
          SELECT 1 FROM jsonb_array_elements(topic->'concepts') group_item,
            jsonb_array_elements_text(COALESCE(group_item->'identity_card_keys','[]'::jsonb) ||
              (SELECT jsonb_agg(item->>'key') FROM jsonb_array_elements(group_item->'cards') item)) item(key)
          WHERE q.id = md5(v_project_id::text || ':java-foundations-v1:card:' ||
            (topic->>'key') || ':' || (group_item->>'key') || ':' || item.key)::uuid
        );
      END IF;
    END IF;
    IF v_topic_id IS NULL THEN
      SELECT count(*) INTO matches FROM public.decks d WHERE d.project_id = v_project_id AND EXISTS (
        SELECT 1 FROM jsonb_array_elements_text((topic->'aliases') || jsonb_build_array(topic->>'title')) alias(name)
        WHERE regexp_replace(lower(trim(d.name)), '[^a-z0-9]+', '', 'g') = regexp_replace(lower(trim(alias.name)), '[^a-z0-9]+', '', 'g')
      );
      IF matches > 1 THEN RAISE EXCEPTION 'Several decks match topic %. Resolve duplicate topic names before seeding.', topic->>'title'; END IF;
      SELECT d.id INTO v_topic_id FROM public.decks d WHERE d.project_id = v_project_id AND EXISTS (
        SELECT 1 FROM jsonb_array_elements_text((topic->'aliases') || jsonb_build_array(topic->>'title')) alias(name)
        WHERE regexp_replace(lower(trim(d.name)), '[^a-z0-9]+', '', 'g') = regexp_replace(lower(trim(alias.name)), '[^a-z0-9]+', '', 'g')
      );
      IF v_topic_id IS NULL THEN
        INSERT INTO public.decks (id, project_id, name, description)
          VALUES (seeded_id, v_project_id, topic->>'title', topic->>'objective') RETURNING id INTO v_topic_id;
        decks_added := decks_added + 1;
      END IF;
    END IF;

    FOR concept IN SELECT value FROM jsonb_array_elements(topic->'concepts') LOOP
      -- A complete seeded group needs no parent lookup or insert. This also
      -- preserves renamed/reassigned concepts rather than adding empty copies.
      SELECT count(*) INTO matches FROM public.cards c WHERE c.deck_id = v_topic_id AND EXISTS (
        SELECT 1 FROM jsonb_array_elements(concept->'cards') item
        WHERE c.id = md5(v_project_id::text || ':java-foundations-v1:card:' || (topic->>'key') || ':' || (concept->>'key') || ':' || (item->>'key'))::uuid
      );
      IF matches = jsonb_array_length(concept->'cards') THEN CONTINUE; END IF;
      seeded_id := md5(v_topic_id::text || ':java-foundations-v1:concept:' || (concept->>'key'))::uuid;
      IF EXISTS (SELECT 1 FROM public.concepts c WHERE c.id = seeded_id AND c.deck_id <> v_topic_id) THEN
        RAISE EXCEPTION 'The seeded concept was moved to another deck. No changes were committed.';
      END IF;
      SELECT c.id INTO v_concept_id FROM public.concepts c WHERE c.id = seeded_id AND c.deck_id = v_topic_id;
      IF v_concept_id IS NULL THEN
        SELECT count(DISTINCT c.concept_id) INTO matches FROM public.cards c
        JOIN public.concepts parent ON parent.id = c.concept_id AND parent.deck_id = v_topic_id
        WHERE c.deck_id = v_topic_id AND EXISTS (
          SELECT 1 FROM jsonb_array_elements_text(
            COALESCE(concept->'identity_card_keys', '[]'::jsonb) ||
            (SELECT jsonb_agg(item->>'key') FROM jsonb_array_elements(concept->'cards') item)
          ) item(key)
          WHERE c.id = md5(v_project_id::text || ':java-foundations-v1:card:' ||
            (topic->>'key') || ':' || (concept->>'key') || ':' || item.key)::uuid
        );
        IF matches > 1 THEN RAISE EXCEPTION 'Existing questions for concept % have multiple parents. Resolve manually; no data was changed.', concept->>'title'; END IF;
        IF matches = 1 THEN
          SELECT DISTINCT c.concept_id INTO v_concept_id FROM public.cards c
          JOIN public.concepts parent ON parent.id = c.concept_id AND parent.deck_id = v_topic_id
          WHERE c.deck_id = v_topic_id AND EXISTS (
            SELECT 1 FROM jsonb_array_elements_text(
              COALESCE(concept->'identity_card_keys', '[]'::jsonb) ||
              (SELECT jsonb_agg(item->>'key') FROM jsonb_array_elements(concept->'cards') item)
            ) item(key)
            WHERE c.id = md5(v_project_id::text || ':java-foundations-v1:card:' ||
              (topic->>'key') || ':' || (concept->>'key') || ':' || item.key)::uuid
          );
        END IF;
      END IF;
      IF v_concept_id IS NULL THEN
        SELECT count(*) INTO matches FROM public.concepts c WHERE c.deck_id = v_topic_id AND lower(trim(c.title)) = lower(trim(concept->>'title'));
        IF matches > 1 THEN RAISE EXCEPTION 'Several concepts match %. Resolve duplicates before seeding.', concept->>'title'; END IF;
        SELECT c.id INTO v_concept_id FROM public.concepts c WHERE c.deck_id = v_topic_id AND lower(trim(c.title)) = lower(trim(concept->>'title'));
        IF v_concept_id IS NULL THEN
          INSERT INTO public.concepts (id, deck_id, title, objective, learning_order)
            VALUES (seeded_id, v_topic_id, concept->>'title', concept->>'objective', (concept->>'learning_order')::integer) RETURNING id INTO v_concept_id;
          concepts_added := concepts_added + 1;
        END IF;
      END IF;

      FOR card IN SELECT value FROM jsonb_array_elements(concept->'cards') LOOP
        v_card_id := md5(v_project_id::text || ':java-foundations-v1:card:' || (topic->>'key') || ':' || (concept->>'key') || ':' || (card->>'key'))::uuid;
        IF EXISTS (SELECT 1 FROM public.cards c WHERE c.id = v_card_id AND c.deck_id <> v_topic_id) THEN
          RAISE EXCEPTION 'A seeded question now belongs to another deck. No changes were committed.';
        END IF;
        INSERT INTO public.cards (
          id, deck_id, concept_id, question, answer, card_type, distractors,
          is_code, learning_order, interval, ease_factor, repetitions, next_review
        ) VALUES (
          v_card_id, v_topic_id, v_concept_id, card->>'question',
          (card->>'correct_option') || E'\n\n' || (card->>'explanation') || E'\n\nSource: [Official Java 27 reference](' || (card->>'source') || ').',
          'multiple_choice', ARRAY(SELECT jsonb_array_elements_text(card->'distractors')),
          (card->>'is_code')::boolean, (card->>'learning_order')::integer, 0, 2.5, 0, now()
        ) ON CONFLICT (id) DO NOTHING;
        GET DIAGNOSTICS affected = ROW_COUNT;
        cards_added := cards_added + affected;
      END LOOP;
    END LOOP;
  END LOOP;
  RAISE NOTICE 'Java project %: added % topics, % concepts, % questions. Existing data was preserved.', v_project_id, decks_added, concepts_added, cards_added;
  PERFORM set_config('anne.java_core_added', jsonb_build_object(
    'project',v_project_id,'topics_added',decks_added,'concepts_added',concepts_added,
    'questions_added',cards_added)::text,true);
END;
$seed$;
SELECT current_setting('anne.java_core_added')::jsonb AS import_result;
COMMIT;
