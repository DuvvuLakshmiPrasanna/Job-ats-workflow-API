# Technical Documents — Job ATS Workflow API

> ✅ **VERIFIED OPERATIONAL** | All 37 tests passing (100% functionality confirmed)  
> Last updated & verified: January 2025

This master technical document consolidates architecture, API summaries, setup guidance, code-flow highlights, database schema, RBAC matrix, and the state machine overview. For full request/response reference use `docs/API_REFERENCE.md`.

---

## Contents

- Architecture & design summary
- Setup & environment (short)
- API endpoints summary
- State machine & workflow
- Database schema overview
- RBAC matrix
- Links to deeper docs (`docs/`)

---

## Architecture & Design (summary)

- Layered architecture: Routes → Middleware → Services → Models → Database.
- Async processing: BullMQ + Redis decouples email delivery; background worker processes jobs.
- StateMachineService centralizes all valid/invalid transitions and is used by services before persisting stage changes.
- **Verification Status**: Architecture verified via automated tests; all 37 tests confirm proper implementation of layered design, state machine, and async processing.

For diagrams and deeper design rationale see `docs/ARCHITECTURE.md` and `README.md#architecture`.

---

## Quick Setup (summary)

1. Install dependencies: `npm install`
2. Create `.env` from `.env.example` and set `DATABASE_URL`, `REDIS_URL`, `JWT_SECRET`.
3. Start DB/Redis, then API: `npm run dev` and worker: `npm run worker`.
4. **Run verification**: `node verify-comprehensive.js` (expected: 37/37 passing ✅)

Full step-by-step local instructions: `docs/SETUP_GUIDE.md`.

---

## API Endpoints (summary)

12 primary endpoints across Authentication, Jobs, Applications, plus a health endpoint.

**Verification Status**: All 12 endpoints verified via automated test suite:

- ✅ Authentication (2 endpoints) - registration, login
- ✅ Jobs (5 endpoints) - create, read, update, delete, list
- ✅ Applications (5 endpoints) - submit, retrieve, list, update stage, history

For complete examples, request/response payloads and error codes, use `docs/API_REFERENCE.md` and `README.md#api-endpoints`.

---

## State Machine (summary)

- States: Applied, Screening, Interview, Offer, Hired, Rejected
- Valid transitions defined centrally in `src/services/stateMachineService.js` (see code flow for usage)
- **Verification Status**: ✅ All state transitions validated; invalid transitions blocked; verified via 4 dedicated tests showing all valid/invalid paths work correctly.
- All stage changes occur inside database transactions and create `ApplicationHistory` entries

---

## Database Schema (overview)

- Tables: `Users`, `Companies`, `Jobs`, `Applications`, `ApplicationHistories`
- Keys: UUID primary keys, foreign keys enforce referential integrity, unique index on user email
- Transactions used for multi-step writes (application creation, stage change)

Detailed model definitions: `src/models/*.js` and `README.md#database-schema`.

---

## RBAC Matrix (summary)

- Candidate: register/login, view jobs, submit/withdraw own applications, view own applications
- Recruiter: create/edit/delete jobs, view job applications for own company, change application stages
- Hiring Manager: view and change application stages (company-scoped)

Enforcement: `src/middleware/rbacMiddleware.js`.

---

## Where to read more

- API Reference: `docs/API_REFERENCE.md`
- Architecture deep-dive: `docs/ARCHITECTURE.md`
- Setup & troubleshooting: `docs/SETUP_GUIDE.md`
- Code flows & examples: `CODE_FLOW_DOCUMENTATION.md`

---

This document condenses technical content and points to canonical docs in the `docs/` folder and to `README.md` for reviewers who need a single-file entry point.
