# Claims

One file per agent-task. **Never edit someone else's claim file**, and never
put your claim in a shared markdown table — concurrent agents conflict on
tables and never conflict on new files.

Filename: `<YYYY-MM-DD>-<area>-<slug>.md`
Example: `2026-08-07-siku-scale-editor.md`

Template — copy this, fill it, commit it in your first commit:

```md
# <area> — <one-line task>

- Branch: agent/<area>-<slug>
- Started: YYYY-MM-DD
- State: in progress | shipped (PR #N) | handed off
- Shared files touched: <none | list>

<≤3 lines: what you're doing and where it stands>

Signed: <program> | <model> | <effort>
```

Update `State` before you finish. Consolidation sessions fold finished claims
into `STATUS.md` and delete the files, so this directory stays short enough to
read in one glance.
