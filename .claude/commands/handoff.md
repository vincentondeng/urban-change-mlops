---
description: Write the end-of-session handoff so the next session can start cold
---

Write the handoff for this session. It's done when all five of these are true:

1. `docs/handoff/HANDOFF.md` is **rewritten** (not appended) with the same headings it has now:
   today's date, current checkpoint, spend to date, State (facts only: what exists, what runs, the
   split hash if frozen), Next steps (numbered and concrete enough to start without re-reading the
   conversation), Open questions for the user, Gotchas (anything that cost time this session). Keep it
   under 40 lines.
2. One line is added to the end of `docs/handoff/history.md`: `date — CP — what was done — spend`.
3. Every exit criterion met this session is ticked in `docs/CHECKPOINTS.md`, and any scope or target
   change is in its change log.
4. Any paid usage is in `docs/cost_ledger.md` with the running total updated.
5. The technical documentation reflects this session's work (CLAUDE.md, "Technical documentation")
   and `make docs` builds with zero `!` errors. Mid-checkpoint, note unfinished doc sections under Next steps.

Then tell the user in two or three lines what changed and what the next session starts with.
$ARGUMENTS
