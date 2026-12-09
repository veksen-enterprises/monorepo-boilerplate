---
globs: "apps/api/**/*.test.*,apps/api/**/*.spec.*,apps/server/**/*.test.*,**/src/routes/**/*.test.*,**/src/services/**/*.test.*"
---

# Testing Backend / API Code

How each backend layer is tested. The sample backends follow it: `apps/api-fastify` (Vitest,
pglite) and `apps/api-go` (Go tests, testcontainers). What to mock, and when
`toHaveBeenCalledWith` applies, is decided in `testing-philosophy.md`.

## Business logic — pure functions, no mocks

Pull decisions (validation, defaulting, computed fields, state transitions) out of handlers and
services into pure functions, and test them per `testing-utilities.md`. Business-logic edge cases
are covered there, where nothing needs mocking because nothing is called.

## Each endpoint — integration through the real stack

The contract is the endpoint, not the handler function. Call it the way a client does, through
the full pipeline (routing, body parsing, validation, auth, serialization), with the real
service, the real data access and a real database. Don't call the handler directly and don't
mock the service.

```ts
// apps/api-fastify/src/rpc/notes.routes.test.ts — in-process Connect transport, real DB
async function makeClient() {
  const db = await setupTestDb(); // real Postgres + real migrations
  return createClient(NotesServiceDesc, createRouterTransport(makeNotesRoutes(db)));
}

it("creates a note and lists it", async () => {
  const client = await makeClient();

  const created = await client.createNote({ title: "Buy milk", body: "2%" });

  expect(created.note?.title).toBe("Buy milk");
  const { notes } = await client.listNotes({});
  expect(notes).toHaveLength(1);
});
```

For plain HTTP, use the framework's in-process client (`app.inject` in Fastify, `supertest`
elsewhere).

Per endpoint, test the happy path, asserting the response and the rows written, plus the cases
only the real pipeline reaches:

1. **Not found** — nonexistent resource → not-found error.
2. **Auth** — protected endpoint without/with credentials. Drive it with a test token; the token
   verifier (Clerk) is a third-party API, so it is replaced at its boundary (`vi.mock` of
   `@clerk/backend`, `fakeAuth` in Go).
3. **Validation** — invalid input → the validation error.
4. **Scoping** — only the caller's rows come back (another owner's rows excluded).

Khorikov: "check only a single happy path per application service method", plus the edge cases
unit tests can't reach.

## The data layer — real database

Data-access tests run against real Postgres with the real migrations applied: pglite in-process
(`apps/api-fastify/src/test-helpers/setup-test-db.ts`) or testcontainers
(`apps/api-go/internal/testutil`). A fake or sqlite stub misses foreign keys, unique indexes and
Postgres-specific behavior, so tests pass while real queries break.

Write → read back → assert:

```ts
it("creates a note and persists it", async () => {
  const db = await setupTestDb();
  const service = new NotesService(db);

  const note = await service.create({ title: "Standup", body: "ship the api" });

  expect(note.title).toBe("Standup"); // return value
  const row = await db.query.notes.findFirst({ where: eq(notes.id, note.id) });
  expect(row?.body).toBe("ship the api"); // persisted state
});
```

Per method: ordering, filtering and pagination (insert several, assert the subset and order),
state transitions, and constraint errors (conflict, missing record). Assert rows, not which
queries ran.

## Test data

Use small factory functions with sensible defaults and targeted overrides — never copy seed rows
into tests:

```ts
function makeHub(overrides = {}) {
  return {
    name: "Test Hub",
    countryCode: "CA",
    timezone: "America/Toronto",
    ...overrides,
  };
}
```
