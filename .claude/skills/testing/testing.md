---
globs: "**/*.test.*,**/*.spec.*,**/tests/**,**/test/**,**/__tests__/**"
---

# Testing Standards

- Every new feature or bug fix has tests.
- Tests must pass before declaring work complete. Run the full suite (`npm run test`), not just new tests.
- Run `npm run test:coverage` after writing tests. If coverage drops on modified files, investigate.
- Co-locate tests with source: `button.tsx` → `button.test.tsx`.
- Test the contract, not the implementation. Cover happy paths, error paths, and edge cases (empty, null, boundary, invalid).

Test structure, naming, what not to do, and what to mock live in `testing-philosophy.md`.
