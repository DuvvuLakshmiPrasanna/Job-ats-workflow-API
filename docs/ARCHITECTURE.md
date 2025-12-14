# Architecture & Design Document

## System Overview

The Job Application Tracking System (ATS) is a backend API designed to manage the complete job application lifecycle using a state machine workflow, asynchronous processing, and role-based access control.

## Architectural Layers

### 1. **Presentation Layer (Routes)**

```
src/routes/
├── authRoutes.js        # Authentication endpoints
├── jobRoutes.js         # Job CRUD endpoints
└── applicationRoutes.js # Application workflow endpoints
```

**Responsibilities:**

- Parse HTTP requests
- Validate input using express-validator
- Delegate to services
- Format HTTP responses
- Error handling at route level

**Key Pattern:**

```javascript
router.post(
  "/submit",
  authMiddleware,
  requireRole("candidate"),
  [validation],
  async (req, res) => {
    // Route handler
  }
);
```

---

### 2. **Business Logic Layer (Services)**

```
src/services/
├── authService.js              # Authentication logic
├── applicationService.js        # Application business logic
└── stateMachineService.js       # Workflow state rules
```

**Responsibilities:**

- Core business logic
- Data validation and transformation
- Workflow enforcement
- Service coordination
- Error handling

**Example - ApplicationService:**

```javascript
async submitApplication(candidateId, jobId, resumeUrl, coverLetter) {
  // Check job exists
  // Check no duplicate
  // Create application (transaction)
  // Create history record
  // Queue email notifications
  return application
}
```

---

### 3. **Data Access Layer (Models)**

```
src/models/
├── User.js
├── Company.js
├── Job.js
├── Application.js
├── ApplicationHistory.js
└── index.js (associations)
```

**Responsibilities:**

- Data model definitions
- Database relationships
- Query helpers
- Data validation

**ORM Used:** Sequelize

---

### 4. **Middleware Layer**

```
src/middleware/
├── authMiddleware.js  # JWT verification
└── rbacMiddleware.js  # Role enforcement
```

**Middleware Stack:**

1. helmet() - Security headers
2. cors() - Cross-origin requests
3. express.json() - Request parsing
4. rateLimit() - DDoS protection
5. authMiddleware - JWT auth (on protected routes)
6. rbacMiddleware - Role-based access (on protected routes)

---

### 5. **Supporting Services**

#### Configuration Layer

```
src/config/
├── database.js        # PostgreSQL connection
├── redis.js           # Redis connection
└── initializeDatabase.js
```

#### Worker Layer

```
src/workers/
├── emailQueue.js      # BullMQ queue definition
├── emailWorker.js     # Email processing logic
└── startWorker.js     # Worker process starter
```

---

## Data Flow Diagrams

### Authentication Flow

```
Client Request
    ↓
authRoutes.post('/login')
    ↓
AuthService.loginUser(email, password)
    ├─ Find user by email
    ├─ Compare password hash
    └─ Generate JWT token
    ↓
Response with token + user data
    ↓
Client stores token in localStorage
```

### Application Submission Flow

```
Client Request: POST /applications/submit
    ↓
authMiddleware (verify JWT)
    ↓
requireRole('candidate') (check role)
    ↓
Request validation (jobId, resumeUrl)
    ↓
ApplicationService.submitApplication()
    ├─ Database Transaction START
    ├─ Verify job exists & is open
    ├─ Check no duplicate application
    ├─ Create Application record
    ├─ Create ApplicationHistory record
    ├─ Transaction COMMIT
    └─ Database Transaction END
    ↓
Queue email notifications
    ├─ Email 1: Confirmation to candidate
    └─ Email 2: Notification to recruiter
    ↓
Response 201 with application data
    ↓
Email Worker Process (separate)
    ├─ Dequeue job
    ├─ Send via SendGrid
    ├─ Log result
    └─ Remove from queue on success
```

### State Transition Flow

```
Client Request: PUT /applications/{id}/stage
    ↓
authMiddleware → requireRole('recruiter', 'hiring_manager')
    ↓
Fetch application record
    ↓
StateMachineService.isValidTransition(currentStage, newStage)
    ├─ Check transition rules
    └─ Return true/false
    ↓
If valid:
    ├─ Database Transaction START
    ├─ Update application.stage
    ├─ Create ApplicationHistory record
    ├─ Transaction COMMIT
    ├─ Queue email notification
    └─ Response 200
    ↓
If invalid:
    └─ Response 400 with error message
```

---

## Database Schema & Relationships

### Tables

**Users**

- Stores all user accounts (candidates, recruiters, hiring managers)
- Password stored as bcrypt hash
- companyId links recruiters to their company

**Companies**

- Represents hiring organizations
- One company → many users (recruiters/hiring managers)
- One company → many jobs

**Jobs**

- Job postings created by recruiters
- Linked to company & creator user
- Status: open/closed

**Applications**

- Records of candidate applications
- Unique constraint: (candidateId, jobId) - one application per candidate per job
- stage: Applied, Screening, Interview, Offer, Hired, Rejected

**ApplicationHistory**

- Audit trail of all stage changes
- Every transition creates a history record
- Stores: previousStage, newStage, changedBy, reason

### Indexes

```sql
-- Enforce unique application per candidate-job pair
UNIQUE INDEX idx_application_candidate_job ON Applications(candidateId, jobId);

-- Query performance
INDEX idx_application_stage ON Applications(stage);
INDEX idx_application_candidateId ON Applications(candidateId);
INDEX idx_job_companyId ON Jobs(companyId);
INDEX idx_user_companyId ON Users(companyId);
```

---

## Security Architecture

### Authentication

```
User Login → Password Hash Verification → JWT Generation
              ↓
              {
                userId: uuid,
                email: string,
                role: enum,
                companyId: uuid,
                iat: timestamp,
                exp: timestamp + 24h
              }
```

**Implementation:**

- bcryptjs: Password hashing with salt rounds = 10
- jsonwebtoken: JWT generation & verification
- Token stored in Authorization header: `Bearer {token}`
- Token expiry: 24 hours

### Authorization

```
Protected Route
    ↓
authMiddleware: Verify JWT signature & expiry
    ↓
rbacMiddleware: Check user.role in allowedRoles
    ↓
Service Layer: Verify company/resource ownership
    ↓
Grant access or 403 Forbidden
```

### Multi-Tenancy

```
Recruiter tries to access job from different company
    ↓
Service Layer:
    if (req.user.companyId !== job.companyId) {
        return 403 Forbidden
    }
```

### Sensitive Data Protection

```javascript
// Never return password
User.findAll({
  attributes: ["id", "firstName", "lastName", "email"],
});

// Exclude from responses
delete user.password;
```

### Network Security

- **Helmet.js**: Sets security headers
  - Strict-Transport-Security (HSTS)
  - X-Frame-Options: deny
  - X-Content-Type-Options: nosniff
  - Content-Security-Policy
- **CORS**: Whitelist trusted domains
- **Rate Limiting**: 100 requests per 15 minutes per IP
- **Input Validation**: express-validator on all inputs

---

## Asynchronous Processing

### Queue Architecture

```
Redis Queue (BullMQ)
├─ Job Type: send-application-confirmation
├─ Job Type: send-new-application-notification
└─ Job Type: send-stage-change-notification

Email Worker Process (Node.js)
├─ Polls Redis queue
├─ Processes jobs with concurrency=5
├─ Integrates with SendGrid API
└─ Retries failed jobs (exponential backoff)
```

### Job Lifecycle

```
1. Job Created
   └─ Added to Redis queue with metadata

2. Job Processed
   ├─ Worker dequeues (FIFO)
   ├─ Executes email sending logic
   ├─ Logs result
   └─ Emits event (completed/failed)

3. On Success
   └─ Job removed from queue

4. On Failure
   ├─ Attempt 1 → Retry after 2s
   ├─ Attempt 2 → Retry after 4s
   ├─ Attempt 3 → Retry after 8s
   └─ After 3 attempts: move to dead letter queue
```

### Benefits

- **Non-blocking**: Email sending doesn't block API responses
- **Resilient**: Automatic retries with exponential backoff
- **Scalable**: Multiple workers can process jobs in parallel
- **Fault-tolerant**: If worker crashes, jobs are preserved in Redis

---

## State Machine Workflow

### Definition

```javascript
const VALID_TRANSITIONS = {
  Applied: ["Screening", "Rejected"],
  Screening: ["Interview", "Rejected"],
  Interview: ["Offer", "Rejected"],
  Offer: ["Hired", "Rejected"],
  Hired: [], // Terminal
  Rejected: [], // Terminal
};
```

### Validation Logic

```javascript
function isValidTransition(currentStage, newStage) {
  return VALID_TRANSITIONS[currentStage]?.includes(newStage) || false;
}

// Usage:
if (!isValidTransition("Applied", "Interview")) {
  throw new Error("Invalid transition");
}
```

### Workflow Rules

1. **Linear Progression**: Applied → Screening → Interview → Offer → Hired
2. **Early Rejection**: Reject at any stage before Hired
3. **Terminal States**: Hired and Rejected have no outgoing transitions
4. **No Reversals**: Can't go backwards (Applied → Rejected → Applied is invalid)
5. **No Skipping**: Can't skip stages (Applied → Interview invalid)

---

## Error Handling Strategy

### HTTP Status Codes

| Code | Scenario                     | Example                       |
| ---- | ---------------------------- | ----------------------------- |
| 201  | Resource created             | POST /applications/submit     |
| 200  | Success                      | GET /jobs                     |
| 400  | Bad request/validation error | Invalid email format          |
| 401  | Unauthorized                 | Missing/invalid JWT token     |
| 403  | Forbidden                    | Candidate tries to create job |
| 404  | Not found                    | GET /jobs/invalid-id          |
| 500  | Server error                 | Database connection failure   |

### Error Response Format

```json
{
  "error": "Human-readable error message",
  "details": "Additional context (optional)"
}
```

### Global Error Handler

```javascript
app.use((err, req, res, next) => {
  console.error("Error:", err);
  res.status(err.status || 500).json({
    error: err.message || "Internal server error",
  });
});
```

---

## Testing Strategy

### Unit Tests

**File:** `tests/unit/stateMachine.test.js`

- Test all valid transitions
- Test all invalid transitions
- Test edge cases

**File:** `tests/unit/rbac.test.js`

- Test role-based access control
- Test authorization middleware
- Test unauthenticated requests

### Integration Tests

Future enhancement:

- Full API flow tests
- Database transaction tests
- Queue integration tests

### Running Tests

```bash
npm test              # Run all tests
npm run test:watch   # Watch mode
```

---

## Deployment Considerations

### Environment-Specific Configuration

```javascript
// development: SQLite, logging enabled
// staging: PostgreSQL, verbose logging
// production: PostgreSQL, minimal logging
```

### Database Migrations

```bash
# Sequelize migrations (future)
sequelize migration:generate --name create-tables
npm run db:migrate
```

### Monitoring & Logging

Future enhancements:

- Winston/Pino for structured logging
- Sentry for error tracking
- DataDog for performance monitoring
- ELK stack for centralized logging

---

## Performance Optimization

### Current Implementation

- **Connection Pooling**: PostgreSQL pool (min:0, max:5)
- **Indexes**: On foreign keys and frequently queried fields
- **Transactions**: For critical multi-step operations
- **Async Processing**: Email notifications via queue

### Future Enhancements

- Redis caching for frequently accessed data
- Database query optimization
- Pagination for list endpoints
- Full-text search on jobs/applications
- GraphQL for flexible querying
- CDN for static assets

---

## Monitoring & Observability

### Logging

```javascript
console.log("Message"); // Development
console.error("Error"); // Error tracking
// Future: Winston/Pino for structured logging
```

### Health Checks

```
GET /health
Response: { status: 'ATS API is running', timestamp, environment }
```

### Metrics to Track

Future implementation:

- Request latency
- Error rates
- Queue depth
- Worker processing time
- Database query performance
- API endpoint usage

---

## Version History

| Version | Date       | Changes                                |
| ------- | ---------- | -------------------------------------- |
| 1.0.0   | 2024-12-14 | Initial release with all core features |

---

**Document Version:** 1.0.0
**Last Updated:** December 14, 2024
**Status:** Complete
