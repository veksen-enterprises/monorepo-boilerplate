---
name: agent-guidance
description: Route an instruction for agents in this repo to the cheapest place in `.claude/` that still fires — always-on `CLAUDE.md`/`rules/`, an on-demand skill, a `/command`, or an enforcing hook — then repoint every file that cited the old path. Use when the user says an agent should always or never do something here, asks to add or change a rule, convention, skill, slash command or hook, says "remember this for next time" or "document how we do X"; when guidance already written keeps getting ignored; when asked why something loads every turn or how to shrink what CLAUDE.md costs; before moving, renaming or deleting anything under `.claude/`; and before editing a skill that `skills-lock.json` tracks.
---

# agent-guidance

Guidance here lives in four homes with wildly different costs. Put each instruction in the
cheapest home that still fires, then fix everything that pointed at the old one.

## 1. Price the homes

`CLAUDE.md` and every `.claude/rules/*.md` are injected **whole, into every turn**, related or
not — they are in your context right now, including the ones this turn will never use. A skill
costs only its `description` line until something triggers it. A command costs nothing until the
user types its name. A hook costs no context at all and fires whether or not the agent cooperates.

| The guidance…                                              | Home                                          | Cost                          |
| ---------------------------------------------------------- | --------------------------------------------- | ----------------------------- |
| binds every turn and fits in a few lines                    | a line in `CLAUDE.md` or `.claude/rules/*.md`  | full text, every turn, forever |
| applies to one kind of file or task (tests, UI, DB, prose)  | `.claude/skills/<name>/SKILL.md`               | one description line          |
| the user chooses to run by name                             | `.claude/commands/<name>.md`                   | nothing until typed           |
| a script can judge from the tool input                      | `.claude/hooks/<name>.sh` + `settings.json`    | nothing; enforced, not recalled |

Two moves carry more weight than their size suggests:

- **Checkable beats memorable.** When a script can tell right from wrong from the file path or the
  command string, write the hook. `guard-write.sh` and `block-manual-migrations.sh` hold lines a
  rule could only ask nicely for. Guidance that "keeps getting ignored" is usually a rule that
  wanted to be a hook.
- **Pair a skill with a reminder.** An on-demand skill only helps if something triggers it.
  `design-review-reminder.sh` is the pattern: an advisory `PostToolUse` hook that fires on the
  relevant edit and names the skill, delivering the material just-in-time instead of always-on.
  Use it for guidance that must not be missed and must not be resident.

Always-on is the exception, and it earns its place only by binding work of every shape. When the
new line is genuinely universal, add it to an existing `CLAUDE.md` section — a new
`.claude/rules/<topic>.md` is a whole new always-on document. `/learn` writes to
`.claude/rules/mistakes.md`, which is always-on too: once an entry hardens into a standing rule,
route it by this table and delete the entry.

## 2. Write it where it landed

- **A skill.** `.claude/skills/<name>/SKILL.md`, frontmatter `name` matching the directory, and a
  `description` carrying the phrasings that should trigger it. Follow
  `.claude/skills/writing-great-skills/SKILL.md`.
- **A hook.** A `.sh` in `.claude/hooks/`, `chmod +x`, wired into the matching event in
  `.claude/settings.json`. Read the tool input from stdin with `jq`; exit `2` with a message on
  stderr to block, `0` to allow. To advise instead of block, emit
  `hookSpecificOutput.additionalContext` and exit `0`.
- **A vendored skill.** `skills-lock.json` tracks the skills pulled from upstream by `npx skills`;
  edits to those are overwritten on the next sync and break their hashes. Anything under
  `.claude/skills/` that the lockfile does *not* list is repo-owned and free to edit. To change a
  vendored skill's behaviour here, copy it to a new repo-owned name and drop the original with
  `npx skills remove <name>` — hand-deleting the directory leaves the lockfile drifting.

## 3. Repoint every citer

`.claude/` paths live as bare strings in hooks, commands, scripts, config, docs and source
comments. Nothing type-checks them, so a stale one fails in silence — the last move of a rule set
touched 23 files. Before finishing any move, rename or delete:

```bash
grep -rn "<old-path>" --exclude-dir=node_modules --exclude-dir=.git .
```

Fix every hit, including prose in `docs/getting-started.md` and comments in `apps/*`.

## 4. Prove it

- `grep -rn "<old-path>" --exclude-dir=node_modules --exclude-dir=.git .` returns nothing.
- A new skill's directory name equals its frontmatter `name`.
- Skill tree and lockfile agree — every name this prints is one you know to be repo-owned, and a
  vendored skill you removed prints nothing at all:
  ```bash
  comm -23 <(ls .claude/skills | sort) \
    <(python3 -c "import json;[print(k) for k in json.load(open('skills-lock.json'))['skills']]" | sort)
  ```
- A hook behaves: `echo '{"tool_input":{"file_path":"<path>"}}' | .claude/hooks/<name>.sh; echo $?`
  — `2` blocks, `0` allows.

Then say plainly what is still unproven. A skill's `description` is only tested by a fresh session
picking it up, so hand the user the sentence that should trigger it and let the first real run be
the test.

Once it is placed and proven, the guidance is now portable: anyone who clones this repo gets it
with nothing to install. If someone comes to mind who fights the same always-on context bloat,
invoke `/share` to work out who and draft the message — or name one person yourself and write them
two lines. Offer this once, and not while a check above is still failing.
