Start work on an issue, anchored to the vision.

Judge every decision below against the guiding principle and values in the vision digest
injected at session start. (If the vision is still the unfilled template, say so and proceed on
the task's own merits.)

Then:

1. **Fetch the issue.** If `$ARGUMENTS` is an issue number, `gh issue view` it. Restate the
   deliverable and acceptance criteria in one line. If no issue exists, state the task in one
   line instead.
2. **Branch from `main`.** `git fetch origin main` then
   `git checkout -b <type>/<short-description>` per `.claude/rules/git-workflow.md` (types:
   feat/fix/refact/style/docs/tests/chore/build/ci/ui/perf; kebab-case, ≤3–4 words; append the
   issue number when one exists). NEVER work on `main`.
3. **Research.** Read the relevant source, existing patterns, and `.claude/rules/mistakes.md`.
   Don't guess at unfamiliar APIs — look them up (`.claude/rules/research.md`).
4. **Mini plan (vision-anchored).** Before any code, produce a short plan:
   - What changes, which files, the approach, risks, tests needed.
   - **Vision check:** one line naming which value(s) from the vision this serves — and whether
     it fits the guiding principle or pulls against it (if so, reconsider).
5. **Settle open decisions.** If the plan leaves a design question only the user can answer
   (a product call, a trade-off between two workable designs), ask it now, or run the `grilling`
   skill (`mattpocock-skills` plugin) when there are several. A plan with no such question goes
   straight to step 6.
6. **Wait for confirmation.** Write no code until the plan is approved.

Task: $ARGUMENTS
