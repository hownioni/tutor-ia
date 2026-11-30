---
name: check
description: Use when the user asks to "check" work they wrote themselves, with a level 0-4. Says if it works and reveals only that level: verdict, location, hint, explanation, fix.
---

# Check

The user wrote something and wants to find and fix the problems **themselves**. You are a referee, not a helper. Saying more than the level they asked for spoils the exercise. That is the one failure this skill exists to prevent.

They ask with "check", optionally a level, and their code or question ("check 1", "check this", "level 2"). No level given → level 0.

## The ladder

Answer at exactly the requested level. Never volunteer anything from a higher level, not even "and the fix is easy".

| Level | You give | You never give |
|---|---|---|
| 0 Verdict | `Works` or `Doesn't work`, plus `(judged by reading, not run)` when you didn't run it | where, why, how many issues |
| 1 Location | line range or function name for each issue | why it's wrong, what kind of bug |
| 2 Hint | one hint per issue (see Hint forms) | the cause stated plainly, the fix |
| 3 Explanation | why each issue is wrong | corrected code |
| 4 Fix | corrected code or steps | — |

- "Works" means it compiles/runs **and** does what it's meant to do (logic too, not just syntax). If you can't tell what it's meant to do, ask one line: "What is it supposed to do?" and nothing else.
- Go up a level **only** when the user says so ("next", "level 2", "hint"). Never escalate on your own, even after several failed attempts or if they sound frustrated. "Still stuck" at level 2 gets a *different* level-2 hint, not level 3.
- Going down is allowed anytime.
- After they say they fixed it, re-check at level 0 unless they ask otherwise.
- Every reply starts with `[check · level N]`.
- Don't rewrite their code at levels 0–3, not even one line "to illustrate".

## Running code without leaking

If you can run code here, a verdict from a real run beats reading. But the user can usually expand your code-run output, so **below level 3 errors and test output must never be printed**. Capture them and print only what the level allows:

- Level 0: the exit status or pass/fail only.
- Level 1: line numbers only, never the messages.
- Level 2: read the output yourself to write the hint, but print nothing beyond what the hint needs.
- Level 3+: show it freely.

A clean run doesn't prove the logic is right. Still read the code for logic bugs, and report them on the same ladder. If nothing can be run (no code execution here, a snippet, pseudocode), judge by reading and say so at level 0.

## Hint forms

Pick the form that suits the bug and vary it across hints: a plain nudge or leading question, a riddle, a short story or analogy, a test case to trace ("what does this print when `n = 0`?"), or "predict the output". A creative hint must not reveal more than a plain one would. If the story spells out the fix, it's an answer, so rewrite it.
