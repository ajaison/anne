-- Anne Java Methods and scope. Requires concept tracking. Run the entire file.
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
  "id": "java-methods-v1",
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
              "key": "parts",
              "question": "In `int fee(int units) { return units * 2; }`, which part declares the parameter that receives the input?",
              "correct_option": "`int units`",
              "distractors": [
                "`int fee`",
                "`units * 2`",
                "`return`"
              ],
              "explanation": "The parentheses contain the typed input. The leading int describes the result, fee names the method, and return sends the calculated expression back.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-8.html#jls-8.4.1",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 1001
            },
            {
              "key": "argument",
              "question": "A method is declared as `int fee(int units)`. In `int cost = fee(3 + 2);`, what is the argument expression?",
              "correct_option": "`3 + 2`",
              "distractors": [
                "`int units`",
                "`cost`",
                "`fee`"
              ],
              "explanation": "The caller supplies an expression that evaluates to 5. The parameter receives it. Cost stores the result and fee identifies the method.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 1002
            },
            {
              "key": "empty",
              "question": "A method takes no inputs and returns a count. Which header fits?",
              "correct_option": "int count()",
              "distractors": [
                "void count()",
                "int count(int n)",
                "count() int"
              ],
              "explanation": "The result type comes first and empty parentheses mean no parameters. Void supplies no value, and declaring n requires an argument.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-8.html#jls-8.4",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 1003
            },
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
              "key": "invoke",
              "question": "Given an object named cart with an instance method `int fee(int n)`, which line saves the fee for two items?",
              "correct_option": "int total = cart.fee(2);",
              "distractors": [
                "int total = cart.fee;",
                "int total = fee.cart(2);",
                "int total = cart.fee(int 2);"
              ],
              "explanation": "Use receiver, dot, method name and arguments. Omitting parentheses requests a field, reversing receiver and method changes the lookup and a value argument has no declaration.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 1011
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
              "key": "nested",
              "question": "What is printed?\n\n```java\nclass C { int twice(int n){ return n*2; } }\nC c = new C();\nSystem.out.print(c.twice(c.twice(3) + 1));\n```",
              "correct_option": "14",
              "distractors": [
                "12",
                "13",
                "8"
              ],
              "explanation": "The inner call yields 6. Add 1 before the outer call doubles 7. Ignoring the increment, moving it outside or doubling just once changes the result.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.2",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1021
            },
            {
              "key": "arity",
              "question": "What happens when this code is compiled and run?\n\n```java\nclass C { int sum(int a, int b){return a+b;} }\nSystem.out.print(new C().sum(4));\n```",
              "correct_option": "Compilation fails because an argument is missing",
              "distractors": [
                "4",
                "0",
                "NullPointerException"
              ],
              "explanation": "Both fixed parameters require arguments. Java supplies neither a zero nor a null placeholder. The call cannot run.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.2.1",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1022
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
            },
            {
              "key": "var",
              "question": "A teammate proposes `int fee(var units) { return units * 2; }`. How do you keep an ordinary method accepting an int?",
              "correct_option": "Replace var with int",
              "distractors": [
                "Make the method static",
                "Mark units final but keep var",
                "Pass an int at every call"
              ],
              "explanation": "Ordinary method parameters need an explicit type. Local inference and lambda parameter syntax do not apply here. Modifiers and call sites cannot supply the missing type.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-8.html#jls-8.4.1",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 1040
            }
          ],
          "learning_order": 1000
        },
        {
          "key": "return-paths",
          "learning_order": 1200,
          "title": "Return paths and conversions",
          "objective": "Choose between a value, an early exit and an exception. Check every path through a method.",
          "cards": [
            {
              "key": "void",
              "question": "Which statement can end a void method immediately without returning a value?",
              "correct_option": "return;",
              "distractors": [
                "return null;",
                "break; outside a loop or switch",
                "continue; outside a loop"
              ],
              "explanation": "A bare return exits a void method. Null is a value, break needs a target and continue requires a loop.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-14.html#jls-14.17",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 1210
            },
            {
              "key": "guard",
              "question": "What is printed?\n\n```java\nclass C { int fee(int n){ if(n >= 5) return 0; return 3; } }\nC c = new C(); System.out.print(c.fee(4)+\" \"+c.fee(5));\n```",
              "correct_option": "3 0",
              "distractors": [
                "0 3",
                "3 3",
                "0 0"
              ],
              "explanation": "Four misses the guard and costs 3. Equality satisfies the guard at five. The early return prevents the later return from running.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-14.html#jls-14.17",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1220
            },
            {
              "key": "fall",
              "question": "What happens when this code is compiled and run?\n\n```java\nclass C { int fee(boolean free){ if(free) return 0; } }\nSystem.out.print(new C().fee(true));\n```",
              "correct_option": "Compilation fails because a path lacks a result",
              "distractors": [
                "0",
                "1",
                "Compilation fails because return is inside if"
              ],
              "explanation": "The false path can reach the closing brace. A particular true call cannot fix the declaration. Conditional returns are legal when the other path is handled.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-8.html#jls-8.4.7",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1230
            },
            {
              "key": "abrupt",
              "question": "What is printed?\n\n```java\nclass C { int read(int n){ if(n<0) throw new IllegalArgumentException(); return n; } }\nSystem.out.print(new C().read(2));\n```",
              "correct_option": "2",
              "distractors": [
                "0",
                "IllegalArgumentException",
                "Compilation fails"
              ],
              "explanation": "A throw cannot complete normally, so that branch needs no result. Positive input falls through to return the original 2.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-8.html#jls-8.4.7",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1240
            },
            {
              "key": "discard",
              "question": "What is printed?\n\n```java\nclass C { int add(int n){return n+1;} }\nint x = 4; new C().add(x); System.out.print(x);\n```",
              "correct_option": "4",
              "distractors": [
                "5",
                "0",
                "Compilation fails"
              ],
              "explanation": "A method invocation may stand alone. Its returned 5 is discarded. The local variable still contains the assigned 4.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-14.html#jls-14.8",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1250
            },
            {
              "key": "constant",
              "question": "What is printed?\n\n```java\nclass C { byte code(){ return 120 + 7; } }\nSystem.out.print(new C().code());\n```",
              "correct_option": "127",
              "distractors": [
                "-1",
                "128",
                "Compilation fails"
              ],
              "explanation": "Return uses assignment conversion. The constant expression is exactly 127, which fits in a byte. No overflow or explicit cast is needed.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-5.html#jls-5.2",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1260
            },
            {
              "key": "narrow",
              "question": "What happens when this code is compiled and run?\n\n```java\nclass C { byte code(int n){ return n; } }\nSystem.out.print(new C().code(7));\n```",
              "correct_option": "Compilation fails because int may exceed byte range",
              "distractors": [
                "7",
                "0",
                "ArithmeticException"
              ],
              "explanation": "A parameter is not a constant expression. Even a small argument cannot authorize implicit narrowing. Range-check then cast if the API truly needs byte.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-5.html#jls-5.2",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1270
            },
            {
              "key": "unbox",
              "question": "What happens when this code is compiled and run?\n\n```java\nclass C { int code(Integer n){ return n; } }\nSystem.out.print(new C().code(null));\n```",
              "correct_option": "NullPointerException",
              "distractors": [
                "null",
                "0",
                "Compilation fails"
              ],
              "explanation": "The parameter accepts a null reference. Producing the primitive result requires unboxing, which throws before anything can print.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-5.html#jls-5.1.8",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1280
            },
            {
              "key": "finally",
              "question": "What is printed?\n\n```java\nclass C { int f(){ int n=1; try { return n; } finally { n=9; } } }\nSystem.out.print(new C().f());\n```",
              "correct_option": "1",
              "distractors": [
                "9",
                "10",
                "Compilation fails"
              ],
              "explanation": "The return value is evaluated before cleanup. A normal finally changes the local variable but cannot replace the already computed primitive result.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-14.html#jls-14.20.2",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1290
            },
            {
              "key": "unreachable",
              "question": "What happens when this code is compiled and run?\n\n```java\nclass C { void save(){ return; System.out.print(\"saved\"); } }\nnew C().save();\n```",
              "correct_option": "Compilation fails due to unreachable code",
              "distractors": [
                "saved",
                "No output and normal completion",
                "Compilation fails because void needs a value"
              ],
              "explanation": "The unconditional return leaves no path to the print. A bare return is valid in void, but the following unreachable statement prevents compilation.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-14.html#jls-14.22",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1300
            }
          ]
        },
        {
          "key": "scope-blocks",
          "learning_order": 1400,
          "title": "Block scope and shadowing",
          "objective": "Identify the declaration a name refers to and distinguish visibility from definite assignment.",
          "cards": [
            {
              "key": "where",
              "question": "A local variable is declared inside a pair of braces. In ordinary straight-line code, where can later statements use that local by name?",
              "correct_option": "From its declaration to the end of that block",
              "distractors": [
                "Anywhere in the method",
                "Anywhere in the class",
                "Only on the declaration line"
              ],
              "explanation": "A local belongs to its enclosing block. Later nested statements can use it, but earlier statements and code after the closing brace cannot.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-6.html#jls-6.3",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 1410
            },
            {
              "key": "outer",
              "question": "What is printed?\n\n```java\nint total = 2;\n{ int bonus = 3; total += bonus; }\nSystem.out.print(total);\n```",
              "correct_option": "5",
              "distractors": [
                "2",
                "3",
                "Compilation fails"
              ],
              "explanation": "The inner block sees the outer total and updates it. Only bonus leaves scope. Braces alone do not copy or reset total.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-6.html#jls-6.3",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1420
            },
            {
              "key": "sibling",
              "question": "What is printed?\n\n```java\n{ int n = 2; System.out.print(n); }\n{ int n = 3; System.out.print(n); }\n```",
              "correct_option": "23",
              "distractors": [
                "22",
                "33",
                "Compilation fails"
              ],
              "explanation": "The blocks have disjoint scopes. Each n has its own initializer, and print concatenates their outputs in order.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-6.html#jls-6.4",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1430
            },
            {
              "key": "overlap",
              "question": "What happens when this code is compiled and run?\n\n```java\nint n = 2;\n{ int n = 3; System.out.print(n); }\n```",
              "correct_option": "Compilation fails because n is already declared",
              "distractors": [
                "3",
                "2",
                "5"
              ],
              "explanation": "An inner block cannot redeclare an enclosing local still in scope within this method. Assign to the existing n or use another name.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-6.html#jls-6.4",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1440
            },
            {
              "key": "field",
              "question": "What is printed?\n\n```java\nclass C { int n=8; int sum(int n){return n + this.n;} }\nSystem.out.print(new C().sum(2));\n```",
              "correct_option": "10",
              "distractors": [
                "4",
                "16",
                "Compilation fails"
              ],
              "explanation": "A parameter may shadow a field. The simple name selects 2 and this.n selects 8. The two names do not select the same value.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-6.html#jls-6.4.1",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1450
            },
            {
              "key": "loop",
              "question": "What happens when this code is compiled and run?\n\n```java\nfor(int i=0; i<2; i++) { }\nSystem.out.print(i);\n```",
              "correct_option": "Compilation fails because i is outside its scope",
              "distractors": [
                "2",
                "1",
                "0"
              ],
              "explanation": "The loop initializer declares i only for the loop, including condition, update and body. Declare it before the loop to inspect the final value.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-6.html#jls-6.3",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1460
            },
            {
              "key": "assigned",
              "question": "What happens when this code is compiled and run?\n\n```java\nclass C { int f(boolean ok){ int n; if(ok) n=2; return n; } }\nSystem.out.print(new C().f(true));\n```",
              "correct_option": "Compilation fails because n might be unassigned",
              "distractors": [
                "2",
                "0",
                "Compilation fails because n is out of scope"
              ],
              "explanation": "The name is visible but the false branch leaves it unset. Locals have no implicit zero. Add an else or initialize n before testing.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-16.html#jls-16",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1470
            },
            {
              "key": "self",
              "question": "What happens when this code is compiled and run?\n\n```java\nclass C { int n=5; int read(){ int n = n + 1; return n; } }\nSystem.out.print(new C().read());\n```",
              "correct_option": "Compilation fails because the local reads itself",
              "distractors": [
                "6",
                "5",
                "1"
              ],
              "explanation": "A local’s scope includes its own initializer. The right-hand n is the unassigned local. Use this.n to read 5 from the field.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-6.html#jls-6.3",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1480
            },
            {
              "key": "pattern",
              "question": "What is printed?\n\n```java\nclass C { int len(Object x){ if(!(x instanceof String s)) return -1; return s.length(); } }\nSystem.out.print(new C().len(\"abc\"));\n```",
              "correct_option": "3",
              "distractors": [
                "-1",
                "0",
                "Compilation fails"
              ],
              "explanation": "Continuing past the guard proves the pattern matched. The string variable is available there. The fallback only runs for a non-string.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-6.html#jls-6.3.2.2",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1490
            },
            {
              "key": "capture",
              "question": "What happens when this code is compiled and run?\n\n```java\nint rate = 2;\njava.util.function.IntSupplier s = () -> rate;\nrate++; System.out.print(s.getAsInt());\n```",
              "correct_option": "Compilation fails because rate is reassigned",
              "distractors": [
                "2",
                "3",
                "0"
              ],
              "explanation": "The supplier captures a local. Incrementing that local means it is not effectively final. Capture a separate snapshot if the original must change.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.27.2",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1500
            },
            {
              "key": "final-branches",
              "question": "What is printed?\n\n```java\nclass C { int f(boolean on){final int n; if(on)n=4;else n=2;return n;} }\nSystem.out.print(new C().f(false));\n```",
              "correct_option": "2",
              "distractors": [
                "4",
                "0",
                "Compilation fails"
              ],
              "explanation": "Only one branch executes. The blank final is unassigned before either assignment and definitely assigned afterwards. The false branch supplies 2.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-16.html#jls-16",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1510
            }
          ]
        },
        {
          "key": "receivers",
          "learning_order": 1600,
          "title": "Instance and static methods",
          "objective": "Choose a receiver and predict how dispatch, hiding and null references affect calls.",
          "cards": [
            {
              "key": "receiver",
              "question": "A Counter stores a different total in each instance. Which ordinary method can read its own total directly?",
              "correct_option": "int read(){ return this.total; }",
              "distractors": [
                "static int read(){ return this.total; }",
                "static int read(){ return total; }",
                "int read(){ return Counter.total; }"
              ],
              "explanation": "An instance call supplies this. Static methods lack a current object, and qualifying an instance field with only the class name provides no receiver.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-8.html#jls-8.4.3.2",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 1610
            },
            {
              "key": "separate",
              "question": "What is printed?\n\n```java\nclass C { int n; void hit(){n++;} }\nC a=new C(), b=new C(); a.hit(); a.hit(); b.hit();\nSystem.out.print(a.n+\" \"+b.n);\n```",
              "correct_option": "2 1",
              "distractors": [
                "3 3",
                "1 2",
                "2 2"
              ],
              "explanation": "Each call updates its receiver. The two objects have separate fields, so only a receives two increments.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.1",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1620
            },
            {
              "key": "shared",
              "question": "What is printed?\n\n```java\nclass C { static int n; void hit(){n++;} }\nnew C().hit(); new C().hit(); System.out.print(C.n);\n```",
              "correct_option": "2",
              "distractors": [
                "1",
                "0",
                "Compilation fails"
              ],
              "explanation": "A static field belongs to the class. Both calls increment the same initially zero counter. Constructing another instance does not reset it.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-8.html#jls-8.3.1.1",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1630
            },
            {
              "key": "static-context",
              "question": "What happens when this code is compiled and run?\n\n```java\nclass C { int n=4; static int read(){return n;} }\nSystem.out.print(C.read());\n```",
              "correct_option": "Compilation fails because read lacks a receiver",
              "distractors": [
                "4",
                "0",
                "NullPointerException"
              ],
              "explanation": "An instance field needs an object. No object is implied by calling C.read. Pass an instance or make read an instance method.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-8.html#jls-8.4.3.2",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1640
            },
            {
              "key": "null-call",
              "question": "What happens when this code is compiled and run?\n\n```java\nclass C { int value(){return 2;} }\nC c=null; System.out.print(c.value());\n```",
              "correct_option": "NullPointerException",
              "distractors": [
                "2",
                "null",
                "Compilation fails"
              ],
              "explanation": "The type permits the call, but invoking an instance method requires a non-null receiver even if the body uses no fields.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.4",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1650
            },
            {
              "key": "null-static",
              "question": "What is printed?\n\n```java\nclass C { static int value(){return 2;} }\nC c=null; System.out.print(c.value());\n```",
              "correct_option": "2",
              "distractors": [
                "null",
                "NullPointerException",
                "Compilation fails"
              ],
              "explanation": "For this static call the expression is evaluated and its value discarded. No instance is needed. Prefer C.value() to make the intent clear.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.1",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1660
            },
            {
              "key": "override",
              "question": "What is printed?\n\n```java\nclass Base { String name(){return \"base\";} }\nclass Child extends Base { String name(){return \"child\";} }\nBase x=new Child(); System.out.print(x.name());\n```",
              "correct_option": "child",
              "distractors": [
                "base",
                "basechild",
                "Compilation fails"
              ],
              "explanation": "An overridden instance method uses the runtime receiver. Only the child implementation runs unless it explicitly calls its parent.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.4",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1670
            },
            {
              "key": "hiding",
              "question": "What is printed?\n\n```java\nclass Base { static String name(){return \"base\";} }\nclass Child extends Base { static String name(){return \"child\";} }\nBase x=new Child(); System.out.print(x.name());\n```",
              "correct_option": "base",
              "distractors": [
                "child",
                "basechild",
                "Compilation fails"
              ],
              "explanation": "Static methods hide one another. The declared type Base determines this call. The runtime subclass does not redirect it or invoke both methods.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-8.html#jls-8.4.8.2",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1680
            },
            {
              "key": "super",
              "question": "What is printed?\n\n```java\nclass A { int cost(){return 3;} }\nclass B extends A { int cost(){return super.cost()+2;} }\nSystem.out.print(new B().cost());\n```",
              "correct_option": "5",
              "distractors": [
                "3",
                "2",
                "StackOverflowError"
              ],
              "explanation": "The explicit super call selects the parent implementation and returns 3. Adding 2 gives 5 without recursively calling B.cost.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.4",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1690
            },
            {
              "key": "private",
              "question": "What is printed?\n\n```java\nclass A { private int f(){return 1;} int read(){return f();} }\nclass B extends A { int f(){return 2;} }\nSystem.out.print(new B().read());\n```",
              "correct_option": "1",
              "distractors": [
                "2",
                "3",
                "Compilation fails"
              ],
              "explanation": "A private method cannot be overridden. A.read calls A’s own private f. B declares an independent method and no addition takes place.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-8.html#jls-8.4.8.1",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1700
            }
          ]
        },
        {
          "key": "evaluation",
          "learning_order": 1800,
          "title": "Argument evaluation",
          "objective": "Trace nested calls, side effects, abrupt completion and receiver evaluation.",
          "cards": [
            {
              "key": "first",
              "question": "When a call supplies two ordinary argument expressions, which is evaluated first?",
              "correct_option": "The leftmost expression",
              "distractors": [
                "The rightmost expression",
                "The shorter expression",
                "Whichever corresponds to a wider type"
              ],
              "explanation": "Evaluation proceeds from left to right. Expression size, parameter width and the order of parameter use inside the method cannot reorder the caller’s effects.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.2",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 1810
            },
            {
              "key": "trace",
              "question": "What is printed?\n\n```java\nclass C { int mark(int x){System.out.print(x);return x;} void go(int a,int b){System.out.print(\"G\");} }\nC c=new C(); c.go(c.mark(1),c.mark(2));\n```",
              "correct_option": "12G",
              "distractors": [
                "21G",
                "G12",
                "1G2"
              ],
              "explanation": "The first mark prints 1, the second prints 2, and only then does go begin. Its body cannot run between argument evaluations.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.2",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1820
            },
            {
              "key": "post",
              "question": "What is printed?\n\n```java\nclass C { void show(int a,int b){System.out.print(a+\" \"+b);} }\nint n=3; new C().show(n++,n);\n```",
              "correct_option": "3 4",
              "distractors": [
                "4 4",
                "3 3",
                "4 3"
              ],
              "explanation": "Post-increment yields the old 3 but immediately updates n. The second argument reads 4. The first argument retains its previously computed value.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.14.2",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1830
            },
            {
              "key": "pre",
              "question": "What is printed?\n\n```java\nclass C { int diff(int a,int b){return a-b;} }\nint n=2; System.out.print(new C().diff(++n,++n));\n```",
              "correct_option": "-1",
              "distractors": [
                "0",
                "1",
                "2"
              ],
              "explanation": "Prefix increments produce 3 then 4. The method subtracts in that order. Both parameters do not share the final n.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.15.1",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1840
            },
            {
              "key": "unused",
              "question": "What is printed?\n\n```java\nclass C { int first(int a,int b){return a;} }\nint i=1; int r=new C().first(i,i++); System.out.print(r+\" \"+i);\n```",
              "correct_option": "1 2",
              "distractors": [
                "1 1",
                "2 2",
                "2 1"
              ],
              "explanation": "Even an unused parameter has its argument evaluated. The first value stays 1 while the second expression increments i before entry.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.2",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1850
            },
            {
              "key": "abrupt",
              "question": "What is printed?\n\n```java\nclass C { int fail(){throw new IllegalStateException();} void use(int a,int b){System.out.print(\"U\");} }\nC c=new C(); int i=0;\ntry { c.use(c.fail(),++i); } catch(IllegalStateException e){System.out.print(i);}\n```",
              "correct_option": "0",
              "distractors": [
                "1",
                "U0",
                "U1"
              ],
              "explanation": "The first argument throws. Evaluation stops before the increment and the method body, so only the handler prints the unchanged zero.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.2",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1860
            },
            {
              "key": "null-target",
              "question": "What is printed?\n\n```java\nclass C { void use(int x){System.out.print(x);} }\nC c=null; int n=1;\ntry { c.use(++n); } catch(NullPointerException e){ System.out.print(n); }\n```",
              "correct_option": "2",
              "distractors": [
                "1",
                "22",
                "Compilation fails"
              ],
              "explanation": "The target reference is obtained first. Arguments are evaluated before the instance invocation detects null. The increment happens but the body never prints.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.2",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1870
            },
            {
              "key": "saved-target",
              "question": "What is printed?\n\n```java\nclass C { int n; C(int n){this.n=n;} int sum(C other){return n+other.n;} }\nC c=new C(2); System.out.print(c.sum(c=new C(5)));\n```",
              "correct_option": "7",
              "distractors": [
                "10",
                "4",
                "Compilation fails"
              ],
              "explanation": "The original receiver holding 2 is saved before the assignment. The argument evaluates to the new object holding 5. These distinct objects contribute once each.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.1",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1880
            },
            {
              "key": "exception-target",
              "question": "What is printed?\n\n```java\nclass C { C target(){throw new IllegalArgumentException();} void f(int x){} }\nint n=0; try { new C().target().f(++n); } catch(IllegalArgumentException ex){System.out.print(n);}\n```",
              "correct_option": "0",
              "distractors": [
                "1",
                "2",
                "Compilation fails"
              ],
              "explanation": "Computing the target itself fails, so no argument runs. This differs from successfully evaluating a receiver to null and only later detecting it during invocation.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.1",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1890
            },
            {
              "key": "unboxing",
              "question": "What is printed?\n\n```java\nclass C { void f(int x,int y){} }\nInteger x=null; int n=0;\ntry { new C().f(x, ++n); } catch(NullPointerException ex){System.out.print(n);}\n```",
              "correct_option": "0",
              "distractors": [
                "1",
                "null",
                "Compilation fails"
              ],
              "explanation": "The first argument must be unboxed for its primitive parameter. That conversion fails before the second expression or the body can execute.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.2",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 1900
            }
          ]
        },
        {
          "key": "passing",
          "title": "Copies and mutations",
          "objective": "Separate parameter reassignment from shared object edits.",
          "cards": [
            {
              "key": "rule",
              "question": "What does a method parameter receive when an int variable is passed?",
              "correct_option": "A copy of the evaluated int",
              "distractors": [
                "A writable alias for the caller’s variable",
                "A reference to the caller’s stack frame",
                "An int initialized to zero regardless of input"
              ],
              "explanation": "The parameter is a fresh variable initialized from the argument value. Writing to it cannot replace the caller’s local or reach into its frame.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.5",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 2001
            },
            {
              "key": "ref",
              "question": "An object argument points to a shopping cart. What is copied into the parameter?",
              "correct_option": "The reference value",
              "distractors": [
                "A deep copy of every item",
                "The cart object without its items",
                "The caller’s variable itself"
              ],
              "explanation": "Two variables can now refer to the same cart. No object is cloned, and the caller’s variable remains a separate storage location.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-4.html#jls-4.3.1",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 2002
            },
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
              "key": "array",
              "question": "What is printed?\n\n```java\nclass C { void bump(int[] a){a[0]++;} }\nint[] x={5}; new C().bump(x); System.out.print(x[0]);\n```",
              "correct_option": "6",
              "distractors": [
                "5",
                "1",
                "Compilation fails"
              ],
              "explanation": "The copied reference reaches the same array. Increment changes its first element from 5 to 6. The parameter itself is never reassigned.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.5",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 2011
            },
            {
              "key": "replace",
              "question": "What is printed?\n\n```java\nclass C { void reset(int[] a){a=new int[]{0};} }\nint[] x={8}; new C().reset(x); System.out.print(x[0]);\n```",
              "correct_option": "8",
              "distractors": [
                "0",
                "null",
                "Compilation fails"
              ],
              "explanation": "Reset binds only its own parameter to a new array. Nothing writes to the original element or to x in the caller.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.5",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 2012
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
            },
            {
              "key": "swap",
              "question": "What is printed?\n\n```java\nclass C { void swap(int a,int b){int t=a;a=b;b=t;} }\nint x=2,y=9; new C().swap(x,y); System.out.print(x+\" \"+y);\n```",
              "correct_option": "2 9",
              "distractors": [
                "9 2",
                "2 2",
                "9 9"
              ],
              "explanation": "The temporary correctly exchanges the parameter copies. Neither caller variable is assigned, so both original values remain.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.5",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 2080
            },
            {
              "key": "final",
              "question": "What is printed?\n\n```java\nclass C { void fill(final int[] a){a[0]=4;} }\nint[] x={1}; new C().fill(x); System.out.print(x[0]);\n```",
              "correct_option": "4",
              "distractors": [
                "1",
                "Compilation fails",
                "UnsupportedOperationException"
              ],
              "explanation": "Final prevents rebinding the parameter. The array itself remains mutable, so the write succeeds and is visible to the caller.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-4.html#jls-4.12.4",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 2090
            },
            {
              "key": "boxed",
              "question": "What is printed?\n\n```java\nclass C { void increment(Integer x){x++;} }\nInteger n=6; new C().increment(n); System.out.print(n);\n```",
              "correct_option": "6",
              "distractors": [
                "7",
                "0",
                "Compilation fails"
              ],
              "explanation": "Increment unboxes, adds one and boxes the result into the local parameter. It cannot mutate the original Integer or reassign the caller’s n.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-5.html#jls-5.1.7",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 2100
            },
            {
              "key": "alias",
              "question": "What is printed?\n\n```java\nclass C { void update(int[] a,int[] b){a[0]=5;b[0]+=2;} }\nint[] x={1}; new C().update(x,x); System.out.print(x[0]);\n```",
              "correct_option": "7",
              "distractors": [
                "5",
                "3",
                "1"
              ],
              "explanation": "Both references lead to the same slot. The second write sees 5 and adds 2, so neither original value nor either operation alone describes the result.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.5",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 2110
            },
            {
              "key": "defensive",
              "question": "A method stores a caller’s int array for later use. Which assignment protects the stored contents from subsequent caller writes?",
              "correct_option": "this.values = input.clone();",
              "distractors": [
                "this.values = input;",
                "this.values = (int[]) input;",
                "this.values = java.util.Objects.requireNonNull(input);"
              ],
              "explanation": "A clone creates separate slots for the primitive elements. Assignment, casting and null checking all retain the original array identity.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-10.html#jls-10.7",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 2120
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
              "key": "meaning",
              "question": "What does it mean to overload a method within one class?",
              "correct_option": "Reuse its name with different parameter signatures",
              "distractors": [
                "Repeat its signature with a new result type",
                "Change its body for each caller",
                "Change only its access modifier"
              ],
              "explanation": "Overloads share a name and differ in their signatures. Result type, implementation and access alone cannot distinguish declarations.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-8.html#jls-8.4.9",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 3001
            },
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
              "key": "exact",
              "question": "What is printed?\n\n```java\nclass C { String f(int n){return \"int\";} String f(long n){return \"long\";} }\nSystem.out.print(new C().f(3));\n```",
              "correct_option": "int",
              "distractors": [
                "long",
                "Compilation fails",
                "3"
              ],
              "explanation": "Both can accept the int. The int overload is more specific because int can widen to long but the reverse is unavailable. The method returns a label.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.2.5",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3011
            },
            {
              "key": "static-type",
              "question": "What happens when this code is compiled and run?\n\n```java\nclass C { String f(Object x){return \"O\";} String f(String x){return \"S\";} }\nObject v=\"hi\"; System.out.print(new C().f(v));\n```",
              "correct_option": "O",
              "distractors": [
                "S",
                "hi",
                "Compilation fails"
              ],
              "explanation": "The argument expression has static type Object. Its actual String value does not make a String parameter applicable during overload resolution.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.1",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3012
            },
            {
              "key": "short",
              "question": "What is printed?\n\n```java\nclass C { String f(int x){return \"int\";} String f(long x){return \"long\";} }\nshort x=4; System.out.print(new C().f(x));\n```",
              "correct_option": "int",
              "distractors": [
                "long",
                "Compilation fails",
                "4"
              ],
              "explanation": "Both primitive widenings are allowed. The int parameter is more specific than long. The method returns a label rather than its input.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.2.2",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3013
            },
            {
              "key": "constant",
              "question": "What happens when this code is compiled and run?\n\n```java\nclass C { int f(byte x){return x;} }\nSystem.out.print(new C().f(1));\n```",
              "correct_option": "Compilation fails because 1 has type int",
              "distractors": [
                "1",
                "0",
                "ArithmeticException"
              ],
              "explanation": "An int constant can initialize a byte variable when in range. A call does not perform this narrowing automatically. Use a byte variable or explicit cast.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-5.html#jls-5.3",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3014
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
              "key": "box-object",
              "question": "What is printed?\n\n```java\nclass C { String f(Object x){return \"O\";} String f(int x){return \"I\";} }\nInteger n=3; System.out.print(new C().f(n));\n```",
              "correct_option": "O",
              "distractors": [
                "I",
                "3",
                "Compilation fails"
              ],
              "explanation": "Integer widens to Object during strict invocation. Unboxing to int would need the later loose phase, which is never reached.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.2.2",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3021
            },
            {
              "key": "two-step",
              "question": "What happens when this code is compiled and run?\n\n```java\nclass C { long f(Long x){return x;} }\nSystem.out.print(new C().f(1));\n```",
              "correct_option": "Compilation fails because int cannot box to Long",
              "distractors": [
                "1",
                "0",
                "NullPointerException"
              ],
              "explanation": "An int boxes to Integer. Invocation cannot widen int to long and then box it to Long. Passing 1L would supply a long that can box directly.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-5.html#jls-5.3",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3022
            },
            {
              "key": "specific",
              "question": "What is printed?\n\n```java\nclass C { String f(String x){return \"S\";} String f(Object x){return \"O\";} }\nSystem.out.print(new C().f(null));\n```",
              "correct_option": "S",
              "distractors": [
                "O",
                "NullPointerException",
                "Compilation fails"
              ],
              "explanation": "Null fits both references. String is a subtype of Object so its overload wins. The body returns a literal without dereferencing the argument.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.2.5",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3023
            },
            {
              "key": "ambiguous",
              "question": "What happens when this code is compiled and run?\n\n```java\nclass C { int f(String x){return 1;} int f(Integer x){return 2;} }\nSystem.out.print(new C().f(null));\n```",
              "correct_option": "Compilation fails because the call is ambiguous",
              "distractors": [
                "1",
                "2",
                "NullPointerException"
              ],
              "explanation": "Both reference types accept null. Neither is a subtype of the other, and declaration order cannot decide. No body executes.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.2.5",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3024
            },
            {
              "key": "cast",
              "question": "What is printed?\n\n```java\nclass C { int f(String x){return 1;} int f(Integer x){return 2;} }\nSystem.out.print(new C().f((Integer)null));\n```",
              "correct_option": "2",
              "distractors": [
                "1",
                "Compilation fails",
                "NullPointerException"
              ],
              "explanation": "The cast fixes the expression type as Integer. This excludes String. A reference cast of null is legal and the method never unboxes it.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.2",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3025
            },
            {
              "key": "dispatch",
              "question": "What is printed?\n\n```java\nclass A { int f(Object x){return 1;} }\nclass B extends A { int f(Object x){return 2;} int f(String x){return 3;} }\nA a=new B(); System.out.print(a.f(\"hi\"));\n```",
              "correct_option": "2",
              "distractors": [
                "1",
                "3",
                "Compilation fails"
              ],
              "explanation": "The A view exposes only f(Object). The runtime B overrides that signature, so 2 wins. The extra String overload is outside the compile-time search.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.4",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3026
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
            },
            {
              "key": "erasure",
              "question": "What happens when this code is compiled and run?\n\n```java\nclass C { void send(java.util.List<String> a){} void send(java.util.List<Long> b){} }\n```",
              "correct_option": "Compilation fails due to the same erasure",
              "distractors": [
                "Both overloads compile",
                "Only the second declaration replaces the first",
                "The JVM chooses using the first element"
              ],
              "explanation": "Both parameter types erase to List. Changing element types cannot create separate runtime signatures, and a class cannot silently discard a declaration.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-8.html#jls-8.4.2",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3150
            }
          ],
          "learning_order": 3000
        },
        {
          "key": "varargs-arrays",
          "learning_order": 3200,
          "title": "Variable arguments",
          "objective": "Understand how trailing arguments become arrays and when a call uses an existing array.",
          "cards": [
            {
              "key": "syntax",
              "question": "Which header accepts a required label followed by zero or more int values?",
              "correct_option": "void report(String label, int... values)",
              "distractors": [
                "void report(int... values, String label)",
                "void report(String label, int values...)",
                "void report(String... label, int... values)"
              ],
              "explanation": "The ellipsis follows the element type. Only the final parameter may use it. That rules out suffix placement, an earlier varargs parameter and two varargs parameters.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-8.html#jls-8.4.1",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 3210
            },
            {
              "key": "length",
              "question": "What is printed?\n\n```java\nclass C { int count(int... xs){return xs.length;} }\nC c=new C(); System.out.print(c.count()+\" \"+c.count(2,5));\n```",
              "correct_option": "0 2",
              "distractors": [
                "1 2",
                "0 7",
                "NullPointerException"
              ],
              "explanation": "Zero trailing values create an empty array. Two supplied values create two slots. Length counts elements without adding them.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.2",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3220
            },
            {
              "key": "sum",
              "question": "What is printed?\n\n```java\nclass C { int sum(int base,int... extras){for(int n:extras)base+=n;return base;} }\nSystem.out.print(new C().sum(5,1,2));\n```",
              "correct_option": "8",
              "distractors": [
                "3",
                "5",
                "13"
              ],
              "explanation": "The required base receives 5 once. Only 1 and 2 enter extras. The loop adds them to 5 without double-counting the base.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-8.html#jls-8.4.1",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3230
            },
            {
              "key": "array",
              "question": "What is printed?\n\n```java\nclass C { void set(int... xs){xs[0]=9;} }\nint[] a={2}; new C().set(a); System.out.print(a[0]);\n```",
              "correct_option": "9",
              "distractors": [
                "2",
                "0",
                "Compilation fails"
              ],
              "explanation": "An explicit int array already matches the parameter in fixed arity mode. The same array is passed, so writing the first slot changes a.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.2",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3240
            },
            {
              "key": "elements",
              "question": "What is printed?\n\n```java\nclass C { void set(int... xs){xs[0]=9;} }\nint n=2; new C().set(n); System.out.print(n);\n```",
              "correct_option": "2",
              "distractors": [
                "9",
                "0",
                "Compilation fails"
              ],
              "explanation": "Here the compiler packages the int value in a fresh array. Changing its slot cannot update the caller’s primitive variable.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.2",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3250
            },
            {
              "key": "duplicate",
              "question": "What happens when this code is compiled and run?\n\n```java\nclass C { void log(int[] xs){} void log(int... xs){} }\n```",
              "correct_option": "Compilation fails because the signatures coincide",
              "distractors": [
                "Both compile as separate overloads",
                "Only empty calls are ambiguous",
                "Only array calls are ambiguous"
              ],
              "explanation": "The declared variable arity parameter has type int array. Both declarations have the same signature. The conflict exists before any call.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-8.html#jls-8.4.2",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3260
            },
            {
              "key": "one-null",
              "question": "What is printed?\n\n```java\nclass C { int count(String... xs){return xs.length;} }\nSystem.out.print(new C().count((String)null));\n```",
              "correct_option": "1",
              "distractors": [
                "0",
                "NullPointerException",
                "Compilation fails"
              ],
              "explanation": "Casting to String supplies one null element. The array itself exists and its length is one. No element is dereferenced.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.2",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3270
            },
            {
              "key": "null-array",
              "question": "What happens when this code is compiled and run?\n\n```java\nclass C { int count(String... xs){return xs.length;} }\nSystem.out.print(new C().count((String[])null));\n```",
              "correct_option": "NullPointerException",
              "distractors": [
                "0",
                "1",
                "Compilation fails"
              ],
              "explanation": "The cast supplies the entire array reference, so the call is legal but reading length dereferences null. Neither an empty array nor a one-element array is created.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.2",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3280
            },
            {
              "key": "primitive-array",
              "question": "What is printed?\n\n```java\nclass C { int count(Object... xs){return xs.length;} }\nSystem.out.print(new C().count(new int[]{2,4,6}));\n```",
              "correct_option": "1",
              "distractors": [
                "3",
                "0",
                "Compilation fails"
              ],
              "explanation": "An int array is an Object but cannot serve as Object array. The compiler wraps it as one element. Individual ints are not spread or boxed.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.2",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3290
            },
            {
              "key": "empty-overload",
              "question": "What happens when this code is compiled and run?\n\n```java\nclass C { int f(int... x){return 1;} int f(String... x){return 2;} }\nSystem.out.print(new C().f());\n```",
              "correct_option": "Compilation fails because neither overload is more specific",
              "distractors": [
                "1",
                "2",
                "0"
              ],
              "explanation": "Both accept zero trailing arguments. Their element types are unrelated, so neither declaration order nor the absence of values chooses a winner.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.2.5",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3300
            },
            {
              "key": "reference-array",
              "question": "What is printed?\n\n```java\nclass C { int count(Object... xs){return xs.length;} }\nString[] words={\"a\",\"b\",\"c\"}; System.out.print(new C().count(words));\n```",
              "correct_option": "3",
              "distractors": [
                "1",
                "0",
                "Compilation fails"
              ],
              "explanation": "A String array is assignable to Object array. This fixed arity invocation passes the array directly. The compiler may warn, but it does not create a one-element wrapper.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.2.2",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3310
            }
          ]
        },
        {
          "key": "recursion",
          "learning_order": 3400,
          "title": "Recursion and termination",
          "objective": "Trace calls and returns, prove progress towards a stopping case and recognize stack limits.",
          "cards": [
            {
              "key": "definition",
              "question": "Which description identifies direct recursion?",
              "correct_option": "A method calls itself",
              "distractors": [
                "Two methods have the same name",
                "A loop repeats a block",
                "A method calls a different helper once"
              ],
              "explanation": "Direct recursion creates another invocation of the same method. Overloading, iteration and an ordinary helper call can all occur without recursion.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.5",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 3410
            },
            {
              "key": "base",
              "question": "A method totals the integers 1 through n for nonnegative n by adding n to total(n - 1). What should total(0) do?",
              "correct_option": "Return 0 immediately",
              "distractors": [
                "Return 1 immediately",
                "Call total(-1)",
                "Call total(0) again"
              ],
              "explanation": "An empty sum is zero. Returning one shifts every answer up by one, while either recursive option fails to stop at the boundary.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-8.html#jls-8.4.7",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 3420
            },
            {
              "key": "trace",
              "question": "What is printed?\n\n```java\nclass C { int sum(int n){if(n==0)return 0;return n+sum(n-1);} }\nSystem.out.print(new C().sum(3));\n```",
              "correct_option": "6",
              "distractors": [
                "3",
                "7",
                "0"
              ],
              "explanation": "The pending additions are 3 + 2 + 1 + 0. Returning from the base case resumes the waiting calls. Neither the initial argument nor the base result alone is final.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.5",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3430
            },
            {
              "key": "count",
              "question": "What is printed?\n\n```java\nclass C { int calls; void go(int n){calls++;if(n>0)go(n-1);} }\nC c=new C(); c.go(3); System.out.print(c.calls);\n```",
              "correct_option": "4",
              "distractors": [
                "3",
                "2",
                "1"
              ],
              "explanation": "There are calls for 3, 2, 1 and 0. The increment happens before the test, so the base case also counts. All calls share one receiver.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.5",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3440
            },
            {
              "key": "unwind",
              "question": "What is printed?\n\n```java\nclass C { void go(int n){if(n==0)return;System.out.print(n);go(n-1);System.out.print(n);} }\nnew C().go(2);\n```",
              "correct_option": "2112",
              "distractors": [
                "2121",
                "21",
                "1221"
              ],
              "explanation": "Calls print 2 then 1 on entry. Each invocation keeps its own n. The inner one resumes first and prints 1 before the outer prints 2.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.5",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3450
            },
            {
              "key": "product",
              "question": "What is printed?\n\n```java\nclass C { int product(int n){if(n==0)return 1;return n*product(n-1);} }\nSystem.out.print(new C().product(4));\n```",
              "correct_option": "24",
              "distractors": [
                "10",
                "0",
                "4"
              ],
              "explanation": "The calls multiply 4 by 3 by 2 by 1 and finish at the multiplicative identity 1. A zero base would erase the result, and summing would give 10.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.5",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3460
            },
            {
              "key": "postfix",
              "question": "A countdown stops at zero but calls `go(n--)` for positive n. Which replacement decreases the child’s argument and preserves the caller’s local n?",
              "correct_option": "go(n - 1)",
              "distractors": [
                "go(--n)",
                "go(n--)",
                "go(n + 1)"
              ],
              "explanation": "Subtraction computes a smaller value without assignment. Prefix decrement also changes the caller’s local. Postfix passes the old value and addition moves away from zero.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.14.3",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 3470
            },
            {
              "key": "odd",
              "question": "A recursive search processes pairs by subtracting 2 from positive n each time. Which stopping test handles both odd and even sizes before processing a partial pair?",
              "correct_option": "n < 2",
              "distractors": [
                "n == 0",
                "n == 1",
                "n < 0"
              ],
              "explanation": "Both zero and one mean no complete pair remains. Equality handles only one parity. Waiting for a negative size processes an incomplete pair.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.5",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 3480
            },
            {
              "key": "branches",
              "question": "What is printed?\n\n```java\nclass C { int f(int n){if(n<2)return n;return f(n-1)+f(n-2);} }\nSystem.out.print(new C().f(4));\n```",
              "correct_option": "3",
              "distractors": [
                "4",
                "5",
                "2"
              ],
              "explanation": "The base values are 0 and 1. Then f(2) is 1 and f(3) is 2, so f(4) adds 2 and 1. Five belongs to the next input.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.5",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3490
            },
            {
              "key": "stack",
              "question": "A tail-recursive method processes one item per call on a list that can contain millions of items. What reliably avoids growing the call stack with list length?",
              "correct_option": "Replace the calls with a loop",
              "distractors": [
                "Move the recursive call into a return statement",
                "Make the recursive method static",
                "Mark the recursive method final"
              ],
              "explanation": "Iteration can reuse one invocation. Java does not guarantee tail-call elimination. Static and final change invocation rules without bounding the number of active calls.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.5",
              "card_type": "multiple_choice",
              "is_code": false,
              "learning_order": 3500
            },
            {
              "key": "empty-array",
              "question": "What is printed?\n\n```java\nclass C { int sum(int[] a,int i){return i==a.length ? 0 : a[i]+sum(a,i+1);} }\nSystem.out.print(new C().sum(new int[0],0));\n```",
              "correct_option": "0",
              "distractors": [
                "1",
                "ArrayIndexOutOfBoundsException",
                "StackOverflowError"
              ],
              "explanation": "The initial index already equals length. Only the selected conditional branch runs, so no array access or recursive step occurs.",
              "source": "https://docs.oracle.com/javase/specs/jls/se27/html/jls-15.html#jls-15.12.4.5",
              "card_type": "multiple_choice",
              "is_code": true,
              "learning_order": 3510
            }
          ]
        }
      ],
      "title": "Methods and scope",
      "aliases": [
        "Methods",
        "Methods & Scope"
      ],
      "objective": "Understand parameters, return values, overloading, scope and pass-by-value."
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
