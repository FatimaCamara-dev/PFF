# Test All API Endpoints - Comprehensive Test Script
Write-Host "=== COMPREHENSIVE API TEST SUITE ===" -ForegroundColor Cyan
Write-Host "Testing all endpoints to ensure 200 status codes`n"

$baseUrl = "http://localhost:8080"
$email = "kanysy02@gmail.com"
$password = "Ndeyefa12"
$token = ""
$userId = ""
$annonceId = ""
$documentId = ""
$personneId = ""
$messageId = ""

# Function to test endpoint
function Test-Endpoint {
    param (
        [string]$method,
        [string]$url,
        [string]$description,
        [object]$body = $null,
        [string]$authToken = "",
        [int]$expectedStatus = 200
    )

    Write-Host "Testing: $description" -ForegroundColor Yellow
    Write-Host "  $method $url"

    $headers = @{}
    if ($authToken) {
        $headers["Authorization"] = "Bearer $authToken"
    }

    try {
        $params = @{
            Uri = $url
            Method = $method
            Headers = $headers
        }

        if ($body -and ($method -eq "POST" -or $method -eq "PUT")) {
            $params["ContentType"] = "application/json"
            $params["Body"] = ($body | ConvertTo-Json -Depth 10)
        }

        $response = Invoke-WebRequest @params
        $statusCode = $response.StatusCode

        if ($statusCode -eq $expectedStatus) {
            Write-Host "  ✅ SUCCESS: $statusCode" -ForegroundColor Green
        } else {
            Write-Host "  ❌ UNEXPECTED STATUS: $statusCode (expected $expectedStatus)" -ForegroundColor Red
        }

        # Store IDs for dependent tests
        if ($description -like "*signup*" -and $response.Content) {
            $global:userId = ($response.Content | ConvertFrom-Json).id
        }
        if ($description -like "*login*" -and $response.Content) {
            $global:token = ($response.Content | ConvertFrom-Json).token
        }
        if ($description -like "*create annonce*" -and $response.Content) {
            $global:annonceId = ($response.Content | ConvertFrom-Json).id
        }
        if ($description -like "*create document*" -and $response.Content) {
            $global:documentId = ($response.Content | ConvertFrom-Json).id
        }
        if ($description -like "*create personne*" -and $response.Content) {
            $global:personneId = ($response.Content | ConvertFrom-Json).id
        }
        if ($description -like "*send message*" -and $response.Content) {
            $global:messageId = ($response.Content | ConvertFrom-Json).id
        }

    } catch {
        $statusCode = $_.Exception.Response.StatusCode.value__
        Write-Host "  ❌ ERROR: $($_.Exception.Message)" -ForegroundColor Red
        if ($statusCode) {
            Write-Host "  Status Code: $statusCode" -ForegroundColor Red
        }
    }
    Write-Host ""
}

# Wait for app to be ready
Write-Host "Waiting for application to start..." -ForegroundColor Yellow
Start-Sleep -Seconds 10

# 1. AUTH ENDPOINTS
Write-Host "=== AUTH ENDPOINTS ===" -ForegroundColor Magenta

# Signup
Test-Endpoint -method "POST" -url "$baseUrl/api/auth/signup" -description "User Signup" -body @{
    firstName = "Test"
    lastName = "User"
    email = "test@example.com"
    phone = "221770000001"
    password = "TestPass123"
}

# Login
Test-Endpoint -method "POST" -url "$baseUrl/api/auth/login" -description "User Login" -body @{
    email = $email
    password = $password
}

# Refresh Token
if ($token) {
    Test-Endpoint -method "POST" -url "$baseUrl/api/auth/refresh" -description "Refresh Token" -authToken $token
}

# Logout
if ($token) {
    Test-Endpoint -method "POST" -url "$baseUrl/api/auth/logout" -description "User Logout" -authToken $token
}

# Me
if ($token) {
    Test-Endpoint -method "GET" -url "$baseUrl/api/auth/me" -description "Get Current User Info" -authToken $token
}

# 2. DOCUMENT ENDPOINTS
Write-Host "=== DOCUMENT ENDPOINTS ===" -ForegroundColor Magenta

# Create Document (requires MODERATOR role)
if ($token) {
    Test-Endpoint -method "POST" -url "$baseUrl/api/documents" -description "Create Document" -body @{
        documentType = "CARTE_IDENTITE"
        documentNumber = "TEST123"
        holderName = "Test Holder"
        holderFirstName = "Test First"
        issueDate = "2020-01-01"
        expiryDate = "2030-01-01"
        issuingAuthority = "Test Authority"
    } -authToken $token -expectedStatus 403  # Expect 403 since user may not be MODERATOR
}

# Get All Documents
Test-Endpoint -method "GET" -url "$baseUrl/api/documents?page=0&size=10" -description "Get All Documents"

# Get All Documents List
Test-Endpoint -method "GET" -url "$baseUrl/api/documents/all" -description "Get All Documents List"

# Get Document Types
Test-Endpoint -method "GET" -url "$baseUrl/api/documents/types" -description "Get Document Types"

# Search Documents
Test-Endpoint -method "GET" -url "$baseUrl/api/documents/search?searchTerm=test" -description "Search Documents"

# Get Documents by Type
Test-Endpoint -method "GET" -url "$baseUrl/api/documents/type/CARTE_IDENTITE" -description "Get Documents by Type"

# Get Documents by Holder
Test-Endpoint -method "GET" -url "$baseUrl/api/documents/holder/Test" -description "Get Documents by Holder"

# Get Documents by Holder First Name
Test-Endpoint -method "GET" -url "$baseUrl/api/documents/holder-first-name/Test" -description "Get Documents by Holder First Name"

# Get Document by Name
Test-Endpoint -method "GET" -url "$baseUrl/api/documents/name/TEST123" -description "Get Document by Name"

# Get Document Count
Test-Endpoint -method "GET" -url "$baseUrl/api/documents/stats/count" -description "Get Document Count"

# Get Document Stats by Type
Test-Endpoint -method "GET" -url "$baseUrl/api/documents/stats/by-type" -description "Get Document Stats by Type"

# 3. ANNONCE ENDPOINTS
Write-Host "=== ANNONCE ENDPOINTS ===" -ForegroundColor Magenta

# Create Annonce
if ($token) {
    Test-Endpoint -method "POST" -url "$baseUrl/api/announcements" -description "Create Annonce" -body @{
        title = "Test Annonce"
        description = "Test description"
        lossDate = "2025-01-01"
        lossLocation = "Test Location"
        lossCity = "Dakar"
        lossPostalCode = "10000"
        rewardAmount = 10000
        rewardDescription = "Test reward"
        isUrgent = $false
        contactPreference = "PHONE"
        document = @{
            documentType = "CARTE_IDENTITE"
            documentNumber = "TEST123"
            holderName = "Test Holder"
            holderFirstName = "Test First"
        }
    } -authToken $token
}

# Get All Announcements
Test-Endpoint -method "GET" -url "$baseUrl/api/announcements?page=0&size=10" -description "Get All Announcements"

# Search Announcements
Test-Endpoint -method "GET" -url "$baseUrl/api/announcements/search?page=0&size=10" -description "Search Announcements"

# Get Urgent Announcements
Test-Endpoint -method "GET" -url "$baseUrl/api/announcements/urgent" -description "Get Urgent Announcements"

# Get Announcements by City
Test-Endpoint -method "GET" -url "$baseUrl/api/announcements/by-city/Dakar" -description "Get Announcements by City"

# Get Announcements by Type
Test-Endpoint -method "GET" -url "$baseUrl/api/announcements/by-type/CARTE_IDENTITE" -description "Get Announcements by Type"

# Get Announcements by Holder
Test-Endpoint -method "GET" -url "$baseUrl/api/announcements/by-holder/Test" -description "Get Announcements by Holder"

# Get Announcement Stats
if ($token) {
    Test-Endpoint -method "GET" -url "$baseUrl/api/announcements/stats" -description "Get Announcement Stats" -authToken $token -expectedStatus 403  # May require MODERATOR
}

# 4. PERSONNE ENDPOINTS
Write-Host "=== PERSONNE ENDPOINTS ===" -ForegroundColor Magenta

# Create Personne (requires MODERATOR)
if ($token) {
    Test-Endpoint -method "POST" -url "$baseUrl/api/personnes" -description "Create Personne" -body @{
        firstName = "Test"
        lastName = "Personne"
        email = "testpersonne@example.com"
        phone = "221770000002"
        address = "Test Address"
        city = "Dakar"
        postalCode = "10000"
        country = "Senegal"
        isVerified = $false
    } -authToken $token -expectedStatus 403
}

# Get All Personnes
Test-Endpoint -method "GET" -url "$baseUrl/api/personnes?page=0&size=10" -description "Get All Personnes"

# Get All Personnes List
Test-Endpoint -method "GET" -url "$baseUrl/api/personnes/all" -description "Get All Personnes List"

# Search Personnes
Test-Endpoint -method "GET" -url "$baseUrl/api/personnes/search?searchTerm=test" -description "Search Personnes"

# Get Personnes by City
Test-Endpoint -method "GET" -url "$baseUrl/api/personnes/city/Dakar" -description "Get Personnes by City"

# Get Personnes by Country
Test-Endpoint -method "GET" -url "$baseUrl/api/personnes/country/Senegal" -description "Get Personnes by Country"

# Get Personnes by Postal Code
Test-Endpoint -method "GET" -url "$baseUrl/api/personnes/postal-code/10000" -description "Get Personnes by Postal Code"

# Get Personnes by Verification Status
Test-Endpoint -method "GET" -url "$baseUrl/api/personnes/verified/false" -description "Get Personnes by Verification Status"

# Get Personne Count
Test-Endpoint -method "GET" -url "$baseUrl/api/personnes/stats/count" -description "Get Personne Count"

# Get Verification Stats
Test-Endpoint -method "GET" -url "$baseUrl/api/personnes/stats/verified" -description "Get Verification Stats"

# Get Personnes by City Stats
Test-Endpoint -method "GET" -url "$baseUrl/api/personnes/stats/by-city" -description "Get Personnes by City Stats"

# 5. MESSAGE ENDPOINTS
Write-Host "=== MESSAGE ENDPOINTS ===" -ForegroundColor Magenta

# Get My Messages
if ($token) {
    Test-Endpoint -method "GET" -url "$baseUrl/api/messages" -description "Get My Messages" -authToken $token
}

# Get Unread Messages
if ($token) {
    Test-Endpoint -method "GET" -url "$baseUrl/api/messages/unread" -description "Get Unread Messages" -authToken $token
}

# Get Unread Message Count
if ($token) {
    Test-Endpoint -method "GET" -url "$baseUrl/api/messages/unread-count" -description "Get Unread Message Count" -authToken $token
}

# Get Conversations
if ($token) {
    Test-Endpoint -method "GET" -url "$baseUrl/api/messages/conversations" -description "Get Conversations" -authToken $token
}

# Get Sent Messages
if ($token) {
    Test-Endpoint -method "GET" -url "$baseUrl/api/messages/sent" -description "Get Sent Messages" -authToken $token
}

# Get Received Messages
if ($token) {
    Test-Endpoint -method "GET" -url "$baseUrl/api/messages/received" -description "Get Received Messages" -authToken $token
}

# Mark All as Read
if ($token) {
    Test-Endpoint -method "PUT" -url "$baseUrl/api/messages/mark-all-read" -description "Mark All Messages as Read" -authToken $token
}

# 6. ADMIN ENDPOINTS
Write-Host "=== ADMIN ENDPOINTS ===" -ForegroundColor Magenta

# Get All Users (requires MODERATOR)
if ($token) {
    Test-Endpoint -method "GET" -url "$baseUrl/api/admin/users" -description "Get All Users" -authToken $token -expectedStatus 403
}

# Get All Announcements (Admin)
if ($token) {
    Test-Endpoint -method "GET" -url "$baseUrl/api/admin/announcements" -description "Get All Announcements (Admin)" -authToken $token -expectedStatus 403
}

# Get Statistics
if ($token) {
    Test-Endpoint -method "GET" -url "$baseUrl/api/admin/statistics" -description "Get Statistics" -authToken $token -expectedStatus 403
}

# Get Expired Announcements
if ($token) {
    Test-Endpoint -method "GET" -url "$baseUrl/api/admin/annonces/expired" -description "Get Expired Announcements" -authToken $token -expectedStatus 403
}

# Test Roles
if ($token) {
    Test-Endpoint -method "GET" -url "$baseUrl/api/admin/test/roles" -description "Test Roles" -authToken $token -expectedStatus 403
}

# 7. USER ENDPOINTS
Write-Host "=== USER ENDPOINTS ===" -ForegroundColor Magenta

# Get User Profile
if ($token) {
    Test-Endpoint -method "GET" -url "$baseUrl/api/users/profile" -description "Get User Profile" -authToken $token
}

# Get All Users (requires ADMIN)
if ($token) {
    Test-Endpoint -method "GET" -url "$baseUrl/api/users" -description "Get All Users" -authToken $token -expectedStatus 403
}

# Get Active Users (requires MODERATOR)
if ($token) {
    Test-Endpoint -method "GET" -url "$baseUrl/api/users/active" -description "Get Active Users" -authToken $token -expectedStatus 403
}

# 8. PROFILE ENDPOINTS
Write-Host "=== PROFILE ENDPOINTS ===" -ForegroundColor Magenta

# Get My Profile
if ($token) {
    Test-Endpoint -method "GET" -url "$baseUrl/api/profile/me" -description "Get My Profile" -authToken $token
}

# Get App Info
Test-Endpoint -method "GET" -url "$baseUrl/api/profile/info" -description "Get App Info"

# Get My Stats
if ($token) {
    Test-Endpoint -method "GET" -url "$baseUrl/api/profile/stats" -description "Get My Stats" -authToken $token
}

Write-Host "=== TEST COMPLETED ===" -ForegroundColor Cyan
Write-Host "Summary:" -ForegroundColor Yellow
Write-Host "  Token: $(if ($token) { 'Obtained' } else { 'Not obtained' })" -ForegroundColor White
Write-Host "  User ID: $(if ($userId) { $userId } else { 'Not set' })" -ForegroundColor White
Write-Host "  Annonce ID: $(if ($annonceId) { $annonceId } else { 'Not set' })" -ForegroundColor White
Write-Host "  Document ID: $(if ($documentId) { $documentId } else { 'Not set' })" -ForegroundColor White
Write-Host "  Personne ID: $(if ($personneId) { $personneId } else { 'Not set' })" -ForegroundColor White
Write-Host "  Message ID: $(if ($messageId) { $messageId } else { 'Not set' })" -ForegroundColor White