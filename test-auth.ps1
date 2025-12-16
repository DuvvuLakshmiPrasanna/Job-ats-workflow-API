$base = 'http://localhost:3000'

# Register Candidate
Write-Host '=== REGISTERING CANDIDATE ===' -ForegroundColor Green
$candBody = @{name='Candidate One'; email='candidate@test.com'; password='Password@123'; role='CANDIDATE'} | ConvertTo-Json
$cand = Invoke-RestMethod -Uri "$base/auth/register" -Method Post -Body $candBody -ContentType 'application/json'
$cand | ConvertTo-Json -Depth 10
Write-Host ''

# Register Recruiter
Write-Host '=== REGISTERING RECRUITER ===' -ForegroundColor Green
$recBody = @{name='Recruiter One'; email='recruiter@test.com'; password='Password@123'; role='RECRUITER'} | ConvertTo-Json
$rec = Invoke-RestMethod -Uri "$base/auth/register" -Method Post -Body $recBody -ContentType 'application/json'
$rec | ConvertTo-Json -Depth 10
Write-Host ''

# Register Hiring Manager
Write-Host '=== REGISTERING HIRING MANAGER ===' -ForegroundColor Green
$mgrBody = @{name='Manager One'; email='manager@test.com'; password='Password@123'; role='HIRING_MANAGER'} | ConvertTo-Json
$mgr = Invoke-RestMethod -Uri "$base/auth/register" -Method Post -Body $mgrBody -ContentType 'application/json'
$mgr | ConvertTo-Json -Depth 10
Write-Host ''

# Test Candidate Login
Write-Host '=== LOGIN CANDIDATE ===' -ForegroundColor Green
$loginBody = @{email='candidate@test.com'; password='Password@123'} | ConvertTo-Json
$candLogin = Invoke-RestMethod -Uri "$base/auth/login" -Method Post -Body $loginBody -ContentType 'application/json'
$candLogin | ConvertTo-Json -Depth 10
Write-Host "Token: $($candLogin.data.token)" -ForegroundColor Cyan
Write-Host ''

# Test Recruiter Login
Write-Host '=== LOGIN RECRUITER ===' -ForegroundColor Green
$recLoginBody = @{email='recruiter@test.com'; password='Password@123'} | ConvertTo-Json
$recLogin = Invoke-RestMethod -Uri "$base/auth/login" -Method Post -Body $recLoginBody -ContentType 'application/json'
$recLogin | ConvertTo-Json -Depth 10
Write-Host "Token: $($recLogin.data.token)" -ForegroundColor Cyan
Write-Host ''

# Test Hiring Manager Login
Write-Host '=== LOGIN HIRING MANAGER ===' -ForegroundColor Green
$mgrLoginBody = @{email='manager@test.com'; password='Password@123'} | ConvertTo-Json
$mgrLogin = Invoke-RestMethod -Uri "$base/auth/login" -Method Post -Body $mgrLoginBody -ContentType 'application/json'
$mgrLogin | ConvertTo-Json -Depth 10
Write-Host "Token: $($mgrLogin.data.token)" -ForegroundColor Cyan
