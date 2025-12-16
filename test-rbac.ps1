$base = 'http://localhost:3000'

# Get tokens from previous authentication
$candToken = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VySWQiOiJmNDhmMTIxZC1kNjRkLTQxMWYtYjU1YS05NDgwNjVmODNlNDkiLCJlbWFpbCI6ImNhbmRpZGF0ZUB0ZXN0LmNvbSIsInJvbGUiOiJjYW5kaWRhdGUiLCJjb21wYW55SWQiOm51bGwsImlhdCI6MTc2NTg5OTQ4OSwiZXhwIjoxNzY1OTg1ODg5fQ.VkZLcmVWgnE66BnWL8f0gVJcF7ySi08GZS_wGK5IEQk"
$recToken = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VySWQiOiIxNWQ0MTg2Ni1lYTE0LTQwZjctYWI5MS1mNWMxYmIyNmI0MmUiLCJlbWFpbCI6InJlY3J1aXRlckB0ZXN0LmNvbSIsInJvbGUiOiJyZWNydWl0ZXIiLCJjb21wYW55SWQiOm51bGwsImlhdCI6MTc2NTg5OTQ4OSwiZXhwIjoxNzY1OTg1ODg5fQ.UxnRXhSZpyewh_Z6_fd47Ot6RgIS2oxn0qtQpTEd7a4"
$mgrToken = "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJ1c2VySWQiOiI5MzIyNDkxYS1jY2M4LTRmZGUtYjQ3MC1lNDUyMzFhZDQ3ZWUiLCJlbWFpbCI6Im1hbmFnZXJAdGVzdC5jb20iLCJyb2xlIjoiaGlyaW5nX21hbmFnZXIiLCJjb21wYW55SWQiOm51bGwsImlhdCI6MTc2NTg5OTQ5MCwiZXhwIjoxNzY1OTg1ODkwfQ.DPea21UZ7gM1dp-PhksUFZBdliduUOJBMTGXj7GxB8s"

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "STEP 2 — RBAC ENFORCEMENT TESTING" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Test 2.1: Candidate trying to create job (should fail with 403)
Write-Host "2.1 CANDIDATE TRYING TO CREATE JOB" -ForegroundColor Yellow
Write-Host "Expected: 403 Forbidden" -ForegroundColor Red
$headers = @{
    'Authorization' = "Bearer $candToken"
    'Content-Type' = 'application/json'
}
$body = @{
    title = "Backend Developer"
    description = "Node.js + PostgreSQL"
    companyId = "f48f121d-d64d-411f-b55a-948065f83e49"
} | ConvertTo-Json

try {
    $resp = Invoke-RestMethod -Uri "$base/jobs" -Method Post -Headers $headers -Body $body
    Write-Host "❌ FAILED - Got 201 instead of 403. Should have been rejected!" -ForegroundColor Red
    $resp | ConvertTo-Json
} catch {
    if ($_.Exception.Response.StatusCode -eq 403) {
        Write-Host "✅ PASSED - Got 403 Forbidden as expected" -ForegroundColor Green
        Write-Host ($_.ErrorDetails.Message | ConvertFrom-Json | ConvertTo-Json) -ForegroundColor Green
    } else {
        Write-Host "❌ FAILED - Got $($_.Exception.Response.StatusCode) instead of 403" -ForegroundColor Red
        Write-Host $_.ErrorDetails.Message -ForegroundColor Red
    }
}
Write-Host ""

# Test 2.2: Recruiter creating a job (should succeed)
Write-Host "2.2 RECRUITER CREATING A JOB" -ForegroundColor Yellow
Write-Host "Expected: 201 Created" -ForegroundColor Green

$headers = @{
    'Authorization' = "Bearer $recToken"
    'Content-Type' = 'application/json'
}

# First need a company for recruiter
Write-Host "Creating company for recruiter..." -ForegroundColor Cyan
$companyBody = @{name='Tech Corp'} | ConvertTo-Json
$company = Invoke-RestMethod -Uri "$base/companies" -Method Post -Body $companyBody -ContentType 'application/json'
$companyId = $company.id
Write-Host "Company created: $companyId" -ForegroundColor Cyan
Write-Host ""

# Now create job
$jobBody = @{
    title = "Backend Developer"
    description = "Node.js + PostgreSQL expertise"
    companyId = $companyId
} | ConvertTo-Json

try {
    $job = Invoke-RestMethod -Uri "$base/jobs" -Method Post -Headers $headers -Body $jobBody
    Write-Host "✅ PASSED - Job created successfully" -ForegroundColor Green
    Write-Host "Job ID: $($job.id)" -ForegroundColor Cyan
    Write-Host "Company ID: $($job.companyId)" -ForegroundColor Cyan
    Write-Host "Created By: $($job.createdBy)" -ForegroundColor Cyan
    $jobId = $job.id
} catch {
    Write-Host "❌ FAILED - Could not create job" -ForegroundColor Red
    Write-Host $_.ErrorDetails.Message -ForegroundColor Red
}
Write-Host ""

# Test 2.3: Hiring Manager trying to delete job (should fail with 403)
Write-Host "2.3 HIRING MANAGER TRYING TO DELETE JOB" -ForegroundColor Yellow
Write-Host "Expected: 403 Forbidden" -ForegroundColor Red

$headers = @{
    'Authorization' = "Bearer $mgrToken"
    'Content-Type' = 'application/json'
}

if ($jobId) {
    try {
        $resp = Invoke-RestMethod -Uri "$base/jobs/$jobId" -Method Delete -Headers $headers
        Write-Host "❌ FAILED - Job was deleted. Should have been rejected!" -ForegroundColor Red
        $resp | ConvertTo-Json
    } catch {
        if ($_.Exception.Response.StatusCode -eq 403) {
            Write-Host "✅ PASSED - Got 403 Forbidden as expected" -ForegroundColor Green
            Write-Host ($_.ErrorDetails.Message | ConvertFrom-Json | ConvertTo-Json) -ForegroundColor Green
        } else {
            Write-Host "❌ FAILED - Got $($_.Exception.Response.StatusCode) instead of 403" -ForegroundColor Red
            Write-Host $_.ErrorDetails.Message -ForegroundColor Red
        }
    }
} else {
    Write-Host "⚠️  SKIPPED - No job ID available from test 2.2" -ForegroundColor Yellow
}
Write-Host ""

# Test 2.4: Recruiter deleting own job (should succeed)
Write-Host "2.4 RECRUITER DELETING OWN JOB" -ForegroundColor Yellow
Write-Host "Expected: 200 OK" -ForegroundColor Green

$headers = @{
    'Authorization' = "Bearer $recToken"
    'Content-Type' = 'application/json'
}

if ($jobId) {
    try {
        $resp = Invoke-RestMethod -Uri "$base/jobs/$jobId" -Method Delete -Headers $headers
        Write-Host "✅ PASSED - Job deleted successfully" -ForegroundColor Green
        Write-Host ($resp | ConvertTo-Json) -ForegroundColor Green
    } catch {
        Write-Host "❌ FAILED - Could not delete job" -ForegroundColor Red
        Write-Host $_.ErrorDetails.Message -ForegroundColor Red
    }
} else {
    Write-Host "⚠️  SKIPPED - No job ID available" -ForegroundColor Yellow
}
Write-Host ""

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "RBAC TESTING COMPLETE" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
