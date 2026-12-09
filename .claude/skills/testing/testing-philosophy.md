---
globs: "**/*.test.*,**/*.spec.*,**/tests/**,**/test/**,**/__tests__/**"
---

# Testing Philosophy

The principles below apply to every test in this codebase, regardless of layer. This file
decides what to mock; the layer files describe only how each layer is tested.

## What to test: The Metz Grid

Classify every behavior by **message direction** and **type** (Sandi Metz, "Magic Tricks of Testing"):

| Message               | Query (returns value)             | Command (causes side effect)                           |
| --------------------- | --------------------------------- | ------------------------------------------------------ |
| **Incoming**          | Assert the return value           | Assert direct public side effects                      |
| **Outgoing**          | Do NOT test (stub for setup only) | Unmanaged system: mock and verify the message was sent |
| **To self (private)** | Do NOT test                       | Do NOT test                                            |

- **Incoming messages** are your public API. Test what they return or what observable state they change.
- **Outgoing commands** to external systems (analytics, third-party APIs, webhooks) are the only place to verify that a call was made. The call IS the behavior.
- **Outgoing queries** to collaborators are tested as incoming messages on the _receiving_ side. Testing them on the sender is duplication.
- **Private methods** are implementation details. If you feel the urge to test one, extract it into its own module and test its public interface.

## Mock discipline: The Khorikov Framework

Decide what to mock based on **managed vs unmanaged dependencies** (Vladimir Khorikov, "Unit Testing"):

- **Managed dependencies** (your own state, your own modules, your database): you control them, so test with real instances. Communications with them are implementation details.
- **Unmanaged dependencies** (network, third-party APIs, email, Slack, time, browser APIs unavailable in the test env): other systems own the contract, so mock these.

Business logic is extracted into pure functions and unit-tested with no mocks (`testing-utilities.md`).

In practice for this project:

- **Mock**: network calls (`fetch`, external APIs — prefer MSW over stubbing `fetch`), email and chat senders, time/dates (`vi.useFakeTimers`), browser APIs not available under jsdom (e.g. `matchMedia`, `IntersectionObserver`), third-party SDKs (e.g. the Clerk token verifier).
- **Don't mock**: the database (use a real Postgres, see `testing-api.md`), your own services and repositories, utilities, components, hooks, context providers (wrap with the real provider instead).

## `toHaveBeenCalledWith` — decision framework

By default, don't use it. It verifies wiring (implementation), not behavior, and breaks when internals are refactored (Fowler: "Mockist tests are more coupled to the implementation of a method").

Use it only when the call is the observable behavior:

1. **Outgoing commands to unmanaged systems**: the outcome is that the call happened (email sent, webhook fired, analytics tracked). There is no return value to check.
2. **Callback props**: a component's contract is that it calls `onSelect(id)` / `onSubmit(values)`. Verifying the callback fired with the right args is the behavior.

For everything else, assert the **end result**: the return value, the rendered output, or the row written. A value passed only to the database is checked by reading the row back. A complex computation is extracted into a pure function and tested by its output.

## Test naming

Tests are specifications. Name them after the behavior, not the implementation.

| Bad (describes mechanism)         | Good (describes behavior)                         |
| --------------------------------- | ------------------------------------------------- |
| should call the store's setter    | should update the count when clicked              |
| should render component correctly | should show the user's name and avatar            |
| should trigger onClick handler    | should open the dialog when the button is pressed |

## Test structure

Follow **Arrange-Act-Assert** (AAA). One behavior per test. No logic in tests (no `if/else`, loops, or `try/catch` for flow control).

Prefer inline setup or pure `setup()` functions over deeply nested `describe` + `beforeEach` chains. Nesting forces variable-mutation tracking across scopes, which makes tests hard to read (Kent C. Dodds, "Avoid Nesting When You're Testing"). One level of `describe` grouping is fine; avoid going deeper.

## What NOT to do

- No smoke tests (`should be defined`, `expect(true).toBe(true)`).
- No duplicate tests with trivially different data.
- No skipping failing tests.
- No massive fixtures. Keep test data minimal — factory functions with sensible defaults and targeted overrides (e.g. `makeUser({ name: "Ada" })`).
- No testing private methods or internal state.
- No `toBeCalledTimes` / `toHaveBeenCalled` as a standalone assertion. Assert the output instead.

## The testing trophy (Kent C. Dodds)

For frontend code, integration tests are the sweet spot: "Write tests. Not too many. Mostly integration." The more your tests resemble how users interact with your software, the more confidence they provide.

| Layer                                    | Volume                     | What it catches                    |
| ---------------------------------------- | -------------------------- | ---------------------------------- |
| **Static** (TypeScript, OxLint)          | Automatic                  | Type errors, lint violations       |
| **Unit** (pure functions, helpers)       | Many, fast                 | Logic bugs in isolated functions   |
| **Integration** (components + providers) | Most investment here       | Wiring bugs, rendering, user flows |
| **E2E**                                  | Few, high-value paths only | Full system integration            |

Push tests as far down as possible. If a unit test covers the case, don't duplicate it in an integration test. If an integration test covers it, don't add an E2E test.

## Sources

- Sandi Metz — "Magic Tricks of Testing" (message classification grid)
- Martin Fowler — "Mocks Aren't Stubs" (classicist vs mockist, state vs behavior verification)
- Vladimir Khorikov — "Unit Testing: Principles, Practices, and Patterns" (managed/unmanaged deps, four pillars)
- Kent C. Dodds — "Testing Trophy", "Testing Implementation Details", "Avoid Nesting When You're Testing"
- Kent Beck — Test Desiderata (behavioral, structure-insensitive, deterministic)
