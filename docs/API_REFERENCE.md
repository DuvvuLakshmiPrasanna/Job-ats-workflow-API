# API Reference

## Base URL

```
http://localhost:3000
```

## Authentication

All protected endpoints require:

```
Authorization: Bearer {token}
```

Get token from `/auth/login` or `/auth/register` responses.

---

## Endpoints Summary

| Method | Endpoint                              | Protected | Roles                                | Purpose               |
| ------ | ------------------------------------- | --------- | ------------------------------------ | --------------------- |
| POST   | /auth/register                        | ✗         | All                                  | Register new user     |
| POST   | /auth/login                           | ✗         | All                                  | Login user            |
| GET    | /jobs                                 | ✗         | All                                  | List all jobs         |
| GET    | /jobs/:jobId                          | ✗         | All                                  | Get job details       |
| POST   | /jobs                                 | ✓         | recruiter                            | Create job            |
| PUT    | /jobs/:jobId                          | ✓         | recruiter                            | Update job            |
| DELETE | /jobs/:jobId                          | ✓         | recruiter                            | Delete job            |
| POST   | /applications/submit                  | ✓         | candidate                            | Submit application    |
| PUT    | /applications/:id/stage               | ✓         | recruiter, hiring_manager            | Change stage          |
| GET    | /applications/:id                     | ✓         | candidate, recruiter, hiring_manager | Get application       |
| GET    | /applications/job/:jobId/applications | ✓         | recruiter                            | List job applications |
| GET    | /applications/my-applications         | ✓         | candidate                            | Get my applications   |
| GET    | /health                               | ✗         | All                                  | Health check          |

---

## Detailed Endpoints

### Authentication Endpoints

#### Register User

Creates a new user account.

```http
POST /auth/register
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "securePassword123",
  "firstName": "John",
  "lastName": "Doe",
  "role": "candidate",
  "companyId": null
}
```

**Parameters:**

| Parameter | Type   | Required | Constraints                              |
| --------- | ------ | -------- | ---------------------------------------- |
| email     | string | Yes      | Valid email format                       |
| password  | string | Yes      | Min 6 characters                         |
| firstName | string | Yes      | Non-empty                                |
| lastName  | string | Yes      | Non-empty                                |
| role      | enum   | Yes      | candidate \| recruiter \| hiring_manager |
| companyId | UUID   | No       | Required for recruiter/hiring_manager    |

**Success Response (201):**

```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": "550e8400-e29b-41d4-a716-446655440000",
    "email": "user@example.com",
    "firstName": "John",
    "lastName": "Doe",
    "role": "candidate"
  }
}
```

**Error Responses:**

```json
// 400 - Email already registered
{ "error": "Email already registered" }

// 400 - Validation error
{ "errors": [{ "msg": "Password must be at least 6 characters", "param": "password" }] }
```

---

#### Login User

Authenticates user and returns JWT token.

```http
POST /auth/login
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "securePassword123"
}
```

**Parameters:**

| Parameter | Type   | Required |
| --------- | ------ | -------- |
| email     | string | Yes      |
| password  | string | Yes      |

**Success Response (200):**

```json
{
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": "550e8400-e29b-41d4-a716-446655440000",
    "email": "user@example.com",
    "firstName": "John",
    "lastName": "Doe",
    "role": "candidate"
  }
}
```

**Error Responses:**

```json
// 401 - Invalid credentials
{ "error": "Invalid email or password" }
```

---

### Job Endpoints

#### Create Job

Creates a new job posting (recruiter only).

```http
POST /jobs
Authorization: Bearer {token}
Content-Type: application/json

{
  "title": "Senior Backend Engineer",
  "description": "We're looking for an experienced Node.js developer...",
  "companyId": "550e8400-e29b-41d4-a716-446655440000"
}
```

**Parameters:**

| Parameter   | Type   | Required |
| ----------- | ------ | -------- |
| title       | string | Yes      |
| description | string | Yes      |
| companyId   | UUID   | Yes      |

**Success Response (201):**

```json
{
  "id": "650e8400-e29b-41d4-a716-446655440001",
  "title": "Senior Backend Engineer",
  "description": "We're looking for an experienced Node.js developer...",
  "status": "open",
  "companyId": "550e8400-e29b-41d4-a716-446655440000",
  "createdBy": "550e8400-e29b-41d4-a716-446655440002",
  "createdAt": "2024-12-14T10:00:00.000Z",
  "updatedAt": "2024-12-14T10:00:00.000Z"
}
```

**Error Responses:**

```json
// 401 - Unauthorized
{ "error": "Missing or invalid authorization header" }

// 403 - Forbidden (not recruiter)
{ "error": "Access denied. Required roles: recruiter" }

// 403 - Forbidden (wrong company)
{ "error": "You can only create jobs for your company" }

// 400 - Validation error
{ "errors": [...] }
```

---

#### Get All Jobs

Retrieves all job postings (public endpoint).

```http
GET /jobs
```

**Query Parameters:** None

**Success Response (200):**

```json
[
  {
    "id": "650e8400-e29b-41d4-a716-446655440001",
    "title": "Senior Backend Engineer",
    "description": "...",
    "status": "open",
    "companyId": "550e8400-e29b-41d4-a716-446655440000",
    "createdBy": "550e8400-e29b-41d4-a716-446655440002",
    "company": {
      "id": "550e8400-e29b-41d4-a716-446655440000",
      "name": "TechCorp Inc",
      "industry": "Technology",
      "website": "https://techcorp.com"
    },
    "createdAt": "2024-12-14T10:00:00.000Z",
    "updatedAt": "2024-12-14T10:00:00.000Z"
  }
]
```

---

#### Get Job Details

Retrieves details of a specific job.

```http
GET /jobs/{jobId}
```

**Path Parameters:**

| Parameter | Type | Required |
| --------- | ---- | -------- |
| jobId     | UUID | Yes      |

**Success Response (200):**

```json
{
  "id": "650e8400-e29b-41d4-a716-446655440001",
  "title": "Senior Backend Engineer",
  "description": "...",
  "status": "open",
  "companyId": "550e8400-e29b-41d4-a716-446655440000",
  "createdBy": "550e8400-e29b-41d4-a716-446655440002",
  "company": { ... },
  "createdAt": "2024-12-14T10:00:00.000Z",
  "updatedAt": "2024-12-14T10:00:00.000Z"
}
```

**Error Responses:**

```json
// 404 - Job not found
{ "error": "Job not found" }
```

---

#### Update Job

Updates a job posting (recruiter, own jobs only).

```http
PUT /jobs/{jobId}
Authorization: Bearer {token}
Content-Type: application/json

{
  "title": "Senior Backend Engineer - Updated",
  "status": "closed"
}
```

**Parameters:** All optional

| Parameter   | Type                 |
| ----------- | -------------------- |
| title       | string               |
| description | string               |
| status      | enum: open \| closed |

**Success Response (200):**

```json
{
  "id": "650e8400-e29b-41d4-a716-446655440001",
  "title": "Senior Backend Engineer - Updated",
  "status": "closed",
  ...
}
```

**Error Responses:**

```json
// 403 - Forbidden (not own job)
{ "error": "You can only update jobs you created" }

// 404 - Not found
{ "error": "Job not found" }
```

---

#### Delete Job

Deletes a job posting (recruiter, own jobs only).

```http
DELETE /jobs/{jobId}
Authorization: Bearer {token}
```

**Success Response (200):**

```json
{
  "message": "Job deleted successfully"
}
```

---

### Application Endpoints

#### Submit Application

Submits an application to a job (candidate only).

```http
POST /applications/submit
Authorization: Bearer {token}
Content-Type: application/json

{
  "jobId": "650e8400-e29b-41d4-a716-446655440001",
  "resumeUrl": "https://example.com/resumes/john-doe.pdf",
  "coverLetter": "I am very interested in this position because..."
}
```

**Parameters:**

| Parameter   | Type   | Required |
| ----------- | ------ | -------- |
| jobId       | UUID   | Yes      |
| resumeUrl   | string | Yes      |
| coverLetter | string | No       |

**Success Response (201):**

```json
{
  "id": "750e8400-e29b-41d4-a716-446655440001",
  "candidateId": "550e8400-e29b-41d4-a716-446655440002",
  "jobId": "650e8400-e29b-41d4-a716-446655440001",
  "stage": "Applied",
  "resume": "https://example.com/resumes/john-doe.pdf",
  "coverLetter": "I am very interested...",
  "createdAt": "2024-12-14T10:30:00.000Z",
  "updatedAt": "2024-12-14T10:30:00.000Z"
}
```

**Side Effects:**

- Email 1: Confirmation sent to candidate
- Email 2: Notification sent to recruiter
- ApplicationHistory record created

**Error Responses:**

```json
// 400 - Job not found or closed
{ "error": "Job not found or is closed" }

// 400 - Duplicate application
{ "error": "You have already applied to this job" }

// 403 - Forbidden (not candidate role)
{ "error": "Access denied. Required roles: candidate" }
```

---

#### Change Application Stage

Moves an application to the next workflow stage.

```http
PUT /applications/{applicationId}/stage
Authorization: Bearer {token}
Content-Type: application/json

{
  "newStage": "Screening",
  "reason": "Resume review completed, moving to screening"
}
```

**Parameters:**

| Parameter | Type   | Required |
| --------- | ------ | -------- |
| newStage  | enum   | Yes      |
| reason    | string | No       |

**Valid Stages:**

- Applied
- Screening
- Interview
- Offer
- Hired
- Rejected

**Success Response (200):**

```json
{
  "id": "750e8400-e29b-41d4-a716-446655440001",
  "candidateId": "550e8400-e29b-41d4-a716-446655440002",
  "jobId": "650e8400-e29b-41d4-a716-446655440001",
  "stage": "Screening",
  "resume": "...",
  "coverLetter": "...",
  "createdAt": "2024-12-14T10:30:00.000Z",
  "updatedAt": "2024-12-14T10:35:00.000Z"
}
```

**Side Effects:**

- Email sent to candidate about status change
- ApplicationHistory record created with previous/new stage

**Error Responses:**

```json
// 400 - Invalid transition
{ "error": "Invalid transition from Applied to Offer. Valid transitions: Screening, Rejected" }

// 403 - Forbidden (different company)
{ "error": "You can only manage applications for your company" }

// 404 - Not found
{ "error": "Application not found" }
```

---

#### Get Application

Retrieves application details (proper authorization required).

```http
GET /applications/{applicationId}
Authorization: Bearer {token}
```

**Success Response (200):**

```json
{
  "id": "750e8400-e29b-41d4-a716-446655440001",
  "candidateId": "550e8400-e29b-41d4-a716-446655440002",
  "jobId": "650e8400-e29b-41d4-a716-446655440001",
  "stage": "Screening",
  "resume": "https://example.com/...",
  "coverLetter": "...",
  "candidate": {
    "id": "550e8400-e29b-41d4-a716-446655440002",
    "firstName": "John",
    "lastName": "Doe",
    "email": "john@example.com"
  },
  "job": {
    "id": "650e8400-e29b-41d4-a716-446655440001",
    "title": "Senior Backend Engineer",
    "description": "..."
  },
  "history": [
    {
      "id": "850e8400-e29b-41d4-a716-446655440001",
      "applicationId": "750e8400-e29b-41d4-a716-446655440001",
      "previousStage": "Applied",
      "newStage": "Screening",
      "changedBy": "550e8400-e29b-41d4-a716-446655440003",
      "reason": "Resume review completed",
      "createdAt": "2024-12-14T10:35:00.000Z"
    }
  ],
  "createdAt": "2024-12-14T10:30:00.000Z",
  "updatedAt": "2024-12-14T10:35:00.000Z"
}
```

**Error Responses:**

```json
// 403 - Forbidden (no permission)
{ "error": "You do not have permission to view this application" }

// 404 - Not found
{ "error": "Application not found" }
```

---

#### Get Job Applications

Lists all applications for a specific job (recruiter, company jobs only).

```http
GET /applications/job/{jobId}/applications?stage=Screening
Authorization: Bearer {token}
```

**Path Parameters:**

| Parameter | Type | Required |
| --------- | ---- | -------- |
| jobId     | UUID | Yes      |

**Query Parameters:**

| Parameter | Type | Values                                                |
| --------- | ---- | ----------------------------------------------------- |
| stage     | enum | Applied, Screening, Interview, Offer, Hired, Rejected |

**Success Response (200):**

```json
[
  {
    "id": "750e8400-e29b-41d4-a716-446655440001",
    "candidateId": "550e8400-e29b-41d4-a716-446655440002",
    "jobId": "650e8400-e29b-41d4-a716-446655440001",
    "stage": "Screening",
    "candidate": {
      "id": "550e8400-e29b-41d4-a716-446655440002",
      "firstName": "John",
      "lastName": "Doe",
      "email": "john@example.com"
    },
    "history": [...]
  }
]
```

**Error Responses:**

```json
// 403 - Forbidden (different company)
{ "error": "You can only view applications for your company" }

// 404 - Job not found
{ "error": "Job not found" }
```

---

#### Get My Applications

Retrieves all applications submitted by the current candidate.

```http
GET /applications/my-applications
Authorization: Bearer {token}
```

**Success Response (200):**

```json
[
  {
    "id": "750e8400-e29b-41d4-a716-446655440001",
    "candidateId": "550e8400-e29b-41d4-a716-446655440002",
    "jobId": "650e8400-e29b-41d4-a716-446655440001",
    "stage": "Screening",
    "job": {
      "id": "650e8400-e29b-41d4-a716-446655440001",
      "title": "Senior Backend Engineer",
      "description": "...",
      "status": "open"
    },
    "history": [...]
  }
]
```

---

### System Endpoints

#### Health Check

Verifies API is running and operational.

```http
GET /health
```

**Success Response (200):**

```json
{
  "status": "ATS API is running",
  "timestamp": "2024-12-14T10:00:00.000Z",
  "environment": "development"
}
```

---

## Error Handling

### Standard Error Response

All errors follow this format:

```json
{
  "error": "Human-readable error message",
  "details": "Additional context (optional)"
}
```

### HTTP Status Codes

| Code | Meaning      | Scenario                        |
| ---- | ------------ | ------------------------------- |
| 200  | OK           | Request successful              |
| 201  | Created      | Resource created                |
| 400  | Bad Request  | Validation error, invalid input |
| 401  | Unauthorized | Missing/invalid authentication  |
| 403  | Forbidden    | Insufficient permissions        |
| 404  | Not Found    | Resource does not exist         |
| 500  | Server Error | Unexpected error                |

---

## Rate Limiting

All endpoints are rate-limited to **100 requests per 15 minutes** per IP address.

**Rate Limit Headers:**

```
X-RateLimit-Limit: 100
X-RateLimit-Remaining: 99
X-RateLimit-Reset: 1702556400000
```

When limit exceeded:

```json
429 Too Many Requests
{
  "error": "Too many requests, please try again later"
}
```

---

## Data Validation

### Email Format

```
Must be valid email: user@domain.com
```

### Password

```
Minimum 6 characters
```

### UUID Format

```
550e8400-e29b-41d4-a716-446655440000
```

### Enum Values

```
role: candidate | recruiter | hiring_manager
status: open | closed
stage: Applied | Screening | Interview | Offer | Hired | Rejected
```

---

**API Reference Version:** 1.0.0
**Last Updated:** December 14, 2024
**Status:** Complete
