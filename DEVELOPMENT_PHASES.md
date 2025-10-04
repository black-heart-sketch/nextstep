## Development Phases Roadmap

This roadmap scaffolds the phases to build the AI-Powered University & Career Recommendation app. It aligns with `workflow.md` and maps to backend workflow tracker step IDs where applicable.

### Conventions
- Use checkboxes to track completion. Mirror backend test-driven steps via `backend/workflow.tracker.json`.
- Run tests: `cd backend && npm test`.
- Advance the tracker: `cd backend && npm run workflow`.

## Phase 0 — Project Setup
- [x] Backend init with health endpoint (Tracker: Step 1)
  - Express app, `GET /health` returns `{status: 'ok'}`.
  - Jest + Supertest in place.
- [ ] Flutter project verification
  - Ensure `lib/main.dart` runs default app (already present in repo).

Acceptance criteria
- [x] `npm test` green in `backend`.
- [ ] Flutter runs on emulator/device.

## Phase 1 — Setup & Authentication
Backend
- [ ] Environment config and MongoDB connection (Tracker: Step 2)
- [ ] User model with hashing + validation (Tracker: Step 4)
- [ ] Auth routes: register, login, reset; JWT access + refresh (Tracker: Step 3)
- [ ] Centralized error handler; input validation (zod/Joi)

Mobile
- [ ] Navigation with `go_router` (Splash, IntroSlider, Login/Signup/Forgot)
- [ ] State management with Riverpod
- [ ] API client using Dio with interceptors
- [ ] Secure token storage policy

Acceptance criteria
- [ ] Auth endpoints fully tested (unit + integration)
- [ ] App can register/login and persist session

## Phase 2 — Core Features
Backend
- [ ] Marks analyze endpoint stub (Tracker: Step 5)
- [ ] Universities endpoints with pagination and filters (Tracker: Step 7)
- [ ] OpenRouter AI integration + schema validation for analyze (Tracker: Step 6)

Mobile
- [ ] MarksEntry form with validation
- [ ] Recommendations list view
- [ ] Universities page with filters (location, tuition, program)

Acceptance criteria
- [ ] `POST /marks/analyze` returns deterministic mock until AI is wired
- [ ] Paginated universities with tested filters

## Phase 3 — Career Insights & Saved Items
Backend
- [ ] Career outlook endpoint (Tracker: Step 8)
- [ ] Saved programs: POST/GET/DELETE, auth required (Tracker: Step 9)

Mobile
- [ ] CareerOutlook page shows growth, salary, skills
- [ ] Saved programs flow (bookmarking and list)

Acceptance criteria
- [ ] Endpoints tested; client CRUD flows work

## Phase 4 — Admin Management
Backend
- [ ] Admin routes with role-based access (Tracker: Step 10)
- [ ] Data management for universities/programs

Mobile
- [ ] N/A (backend-only for now)

Acceptance criteria
- [ ] Role checks enforced and tested

## Phase 5 — Security & Observability
Backend
- [ ] Security middleware: CORS policy, rate limiting, helmet config (Tracker: Step 11)
- [ ] Observability: structured logs, request IDs (Tracker: Step 12)
- [ ] Error envelope standardization, input validation everywhere

Acceptance criteria
- [ ] Security tests pass; logs include request correlation IDs

## Phase 6 — CI/CD & Data Seeding
- [ ] CI configuration and sample seed data (Tracker: Step 13)
- [ ] `.env.example` and environment docs
- [ ] Seed scripts for MongoDB

Acceptance criteria
- [ ] CI runs tests on push/PR; seed command documented and working

## Phase 7 — Optimization & Enhancements
- [ ] AI prompt refinement; caching deduplication by marks hash
- [ ] UI polish, error handling, empty states
- [ ] Push notifications for deadlines (Phase 5 of workflow.md)
- [ ] Offline mode with local caching (Hive/Sqflite)

Acceptance criteria
- [ ] Performance budget documented; core screens under target load times

## Traceability Matrix (Workflow ↔ Tracker)
- Step 1: Backend initialized with health endpoint → Phase 0
- Step 2: Env config + Mongo connection → Phase 1
- Step 3: Auth (JWT access+refresh) → Phase 1
- Step 4: Users model hashing + validation → Phase 1
- Step 5: Marks analyze endpoint stub → Phase 2
- Step 6: OpenRouter AI integration → Phase 2
- Step 7: Universities endpoints (pagination/filters) → Phase 2
- Step 8: Career outlook endpoint → Phase 3
- Step 9: Saved programs → Phase 3
- Step 10: Admin routes & RBAC → Phase 4
- Step 11: Security middleware → Phase 5
- Step 12: Observability/logging → Phase 5
- Step 13: CI + seed data → Phase 6

## How to Update Progress
- Mark backend steps by running: `cd backend && npm run workflow`.
- Update this roadmap’s checkboxes alongside commits to keep product-level visibility. 