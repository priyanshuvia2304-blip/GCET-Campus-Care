param(
    [int]$Port = 8080
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Web.Extensions

$RootDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$DataDir = Join-Path $RootDir 'data'
$DataFile = Join-Path $DataDir 'complaints.json'
$IndexFile = Join-Path $RootDir 'public\index.html'
if (-not (Test-Path $IndexFile)) {
    $IndexFile = Join-Path $RootDir 'index.html'
}

if (-not (Test-Path $DataDir)) {
    New-Item -ItemType Directory -Path $DataDir -Force | Out-Null
}

$JsonSerializer = New-Object System.Web.Script.Serialization.JavaScriptSerializer
$JsonSerializer.MaxJsonLength = 52428800

function Get-DefaultComplaints {
    return @(
        @{
            id = 'GCET-2026-1041'
            studentName = 'Priyanshu Pandey'
            rollNo = '2500971520149'
            department = 'CSE-AIML'
            category = 'Lab & Wi-Fi Infrastructure'
            priority = 'High/Urgent'
            location = 'Block B - Computer Lab 3'
            subject = 'Ubuntu Dual-Boot & LAN Connectivity Down on Systems 12-18'
            description = 'During the Data Structures practical session, systems 12 through 18 in Block B Lab 3 failed to connect to the college intranet and GCC compiler packages were missing.'
            image = ''
            status = 'In Progress'
            remarks = 'IT Support Engineer assigned. Switch port replacement scheduled today at 4:00 PM.'
            createdAt = '2026-12-12 10:30 AM'
            history = @(
                @{ status = 'Pending'; timestamp = '2026-12-12 10:30 AM'; note = 'Complaint registered by student'; by = 'Student' },
                @{ status = 'In Progress'; timestamp = '2026-12-12 01:15 PM'; note = 'IT Support Engineer assigned for switch port replacement'; by = 'Admin / IT Cell' }
            )
        },
        @{
            id = 'GCET-2026-1042'
            studentName = 'Ananya Sharma'
            rollNo = '2400970100042'
            department = 'Civil'
            category = 'Hostel & Mess'
            priority = 'Medium'
            location = 'Girls Hostel - Wing A'
            subject = 'Solar Water Heater Malfunction on 2nd Floor'
            description = 'Hot water supply in Wing A 2nd floor washrooms has been unavailable for the past two mornings due to winter morning peak load.'
            image = ''
            status = 'Resolved'
            remarks = 'Electrician repaired the thermostat relay and auxiliary geyser backup is now active.'
            createdAt = '2026-12-10 08:15 AM'
            history = @(
                @{ status = 'Pending'; timestamp = '2026-12-10 08:15 AM'; note = 'Complaint registered by student'; by = 'Student' },
                @{ status = 'Resolved'; timestamp = '2026-12-10 04:40 PM'; note = 'Thermostat relay repaired; auxiliary geyser active'; by = 'Hostel Warden' }
            )
        },
        @{
            id = 'GCET-2026-1043'
            studentName = 'Rohan Verma'
            rollNo = '2500970130088'
            department = 'IT'
            category = 'Library'
            priority = 'Low'
            location = 'Central Library - Reference Section'
            subject = 'Request for Additional Copies of AKTU Quantum & Cormen Algorithms'
            description = 'With semester exams approaching, reference copies of Introduction to Algorithms (CLRS) are insufficient for 2nd-year students.'
            image = ''
            status = 'Pending'
            remarks = ''
            createdAt = '2026-12-14 02:45 PM'
            history = @(
                @{ status = 'Pending'; timestamp = '2026-12-14 02:45 PM'; note = 'Complaint registered by student'; by = 'Student' }
            )
        },
        @{
            id = 'GCET-2026-1044'
            studentName = 'Siddharth Singh'
            rollNo = '2300970310112'
            department = 'ECE'
            category = 'Transport'
            priority = 'Medium'
            location = 'Route No. 07 (Noida Sec-62 Bus)'
            subject = 'Morning Bus Arrival Delay at Sector 62 Electronic City'
            description = 'College Bus Route 07 has been arriving 20 minutes late at the pick-up point, causing students to miss the 9:00 AM first lecture attendance.'
            image = ''
            status = 'Pending'
            remarks = ''
            createdAt = '2026-12-15 09:20 AM'
            history = @(
                @{ status = 'Pending'; timestamp = '2026-12-15 09:20 AM'; note = 'Complaint registered by student'; by = 'Student' }
            )
        },
        @{
            id = 'GCET-2026-1045'
            studentName = 'Neha Gupta'
            rollNo = '2400970400067'
            department = 'ME'
            category = 'Cleanliness & Sanitation'
            priority = 'High/Urgent'
            location = 'Block A - Ground Floor Drinking Water Cooler'
            subject = 'RO Water Purifier Filter Indicator Blinking Red'
            description = 'The RO drinking water dispenser near the Mechanical Workshop is showing a service warning and water flow is very slow.'
            image = ''
            status = 'Resolved'
            remarks = 'RO cartridges replaced and TDS levels verified at 65 ppm by maintenance staff.'
            createdAt = '2026-12-11 01:10 PM'
            history = @(
                @{ status = 'Pending'; timestamp = '2026-12-11 01:10 PM'; note = 'Complaint registered by student'; by = 'Student' },
                @{ status = 'Resolved'; timestamp = '2026-12-11 05:00 PM'; note = 'RO cartridges replaced; TDS verified at 65 ppm'; by = 'Maintenance Dept' }
            )
        }
    )
}

function Read-ComplaintsStore {
    if (-not (Test-Path $DataFile)) {
        $defaults = Get-DefaultComplaints
        Write-ComplaintsStore -Items $defaults
        return $defaults
    }
    $raw = [System.IO.File]::ReadAllText($DataFile, [System.Text.Encoding]::UTF8)
    if ([string]::IsNullOrWhiteSpace($raw)) {
        return @()
    }
    $parsed = $JsonSerializer.DeserializeObject($raw)
    if ($null -eq $parsed) { return @() }
    return @($parsed)
}

function Write-ComplaintsStore {
    param([array]$Items)
    $json = $JsonSerializer.Serialize(@($Items))
    $tmpFile = "$DataFile.tmp"
    [System.IO.File]::WriteAllText($tmpFile, $json, [System.Text.Encoding]::UTF8)
    Move-Item -Path $tmpFile -Destination $DataFile -Force
}

function Send-HttpResponse {
    param(
        [System.Net.Sockets.NetworkStream]$Stream,
        [int]$StatusCode,
        [string]$StatusText,
        [string]$ContentType,
        [byte[]]$BodyBytes
    )
    $headerText = "HTTP/1.1 $StatusCode $StatusText`r`nContent-Type: $ContentType`r`nContent-Length: $($BodyBytes.Length)`r`nCache-Control: no-store`r`nConnection: close`r`n`r`n"
    $headerBytes = [System.Text.Encoding]::ASCII.GetBytes($headerText)
    $Stream.Write($headerBytes, 0, $headerBytes.Length)
    if ($BodyBytes.Length -gt 0) {
        $Stream.Write($BodyBytes, 0, $BodyBytes.Length)
    }
    $Stream.Flush()
}

function Send-JsonResponse {
    param(
        [System.Net.Sockets.NetworkStream]$Stream,
        [int]$StatusCode,
        [string]$StatusText,
        [object]$Payload
    )
    $json = $JsonSerializer.Serialize($Payload)
    $bytes = [System.Text.Encoding]::UTF8.GetBytes($json)
    Send-HttpResponse -Stream $Stream -StatusCode $StatusCode -StatusText $StatusText -ContentType 'application/json; charset=utf-8' -BodyBytes $bytes
}

function Read-HttpRequest {
    param([System.Net.Sockets.NetworkStream]$Stream)
    $Stream.ReadTimeout = 10000
    $buffer = New-Object byte[] 8192
    $ms = New-Object System.IO.MemoryStream
    $headerEndIdx = -1

    while ($headerEndIdx -lt 0) {
        $read = $Stream.Read($buffer, 0, $buffer.Length)
        if ($read -le 0) { break }
        $ms.Write($buffer, 0, $read)
        $allBytes = $ms.ToArray()
        $text = [System.Text.Encoding]::ASCII.GetString($allBytes)
        $headerEndIdx = $text.IndexOf("`r`n`r`n")
        if ($ms.Length -gt 65536 -and $headerEndIdx -lt 0) {
            throw 'Header too large'
        }
    }

    if ($headerEndIdx -lt 0) { return $null }

    $allBytes = $ms.ToArray()
    $headerStr = [System.Text.Encoding]::ASCII.GetString($allBytes, 0, $headerEndIdx)
    $lines = $headerStr -split "`r`n"
    $requestLine = $lines[0].Split(' ')
    $method = $requestLine[0].ToUpperInvariant()
    $rawPath = $requestLine[1]
    $path = ($rawPath -split '\?')[0]

    $contentLength = 0
    $headers = @{}
    foreach ($line in $lines[1..($lines.Length - 1)]) {
        if ($line -match '^\s*([^:]+?)\s*:\s*(.*)\s*$') {
            $hName = $matches[1].ToLowerInvariant()
            $hVal = $matches[2].Trim()
            $headers[$hName] = $hVal
            if ($hName -eq 'content-length') {
                $contentLength = [int]$hVal
            }
        }
    }

    $bodyStart = $headerEndIdx + 4
    $bodyStream = New-Object System.IO.MemoryStream
    $alreadyReadBody = $allBytes.Length - $bodyStart
    if ($alreadyReadBody -gt 0) {
        $bodyStream.Write($allBytes, $bodyStart, $alreadyReadBody)
    }

    while ($bodyStream.Length -lt $contentLength) {
        $remaining = $contentLength - [int]$bodyStream.Length
        $toRead = [Math]::Min($buffer.Length, $remaining)
        $read = $Stream.Read($buffer, 0, $toRead)
        if ($read -le 0) { break }
        $bodyStream.Write($buffer, 0, $read)
    }

    $bodyText = ''
    if ($contentLength -gt 0 -and $bodyStream.Length -gt 0) {
        $bodyText = [System.Text.Encoding]::UTF8.GetString($bodyStream.ToArray(), 0, [Math]::Min($contentLength, [int]$bodyStream.Length))
    }

    return @{
        Method = $method
        Path = $path
        Headers = $headers
        Body = $bodyText
    }
}

$AdminPasscode = if ($env:ADMIN_PIN) { $env:ADMIN_PIN.Trim() } else { 'CSEAIGCET' }

function Get-Sha256Hex {
    param([string]$Text)
    if ([string]::IsNullOrEmpty($Text)) { return '' }
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try {
        $bytes = [System.Text.Encoding]::UTF8.GetBytes($Text)
        $hash = $sha.ComputeHash($bytes)
        return ([System.BitConverter]::ToString($hash) -replace '-', '').ToLowerInvariant()
    }
    finally {
        $sha.Dispose()
    }
}

function Test-AdminAuthorized {
    param([hashtable]$Headers)
    $provided = if ($Headers.ContainsKey('x-admin-pin')) { [string]$Headers['x-admin-pin'] } else { '' }
    return ($provided.Trim() -ceq $AdminPasscode)
}

function ConvertTo-PublicComplaint {
    param([System.Collections.IDictionary]$Item)
    $copy = @{}
    foreach ($k in $Item.Keys) {
        if ($k -ne 'ownerTokenHash') {
            $copy[$k] = $Item[$k]
        }
    }
    return $copy
}

# Seed store on startup
[void](Read-ComplaintsStore)

$listener = New-Object System.Net.Sockets.TcpListener([System.Net.IPAddress]::Loopback, $Port)
$listener.Start()
Write-Output "GCET CampusCare server listening on http://127.0.0.1:$Port"
Write-Output "Data store: $DataFile"

try {
    while ($true) {
        $client = $listener.AcceptTcpClient()
        try {
            $stream = $client.GetStream()
            $req = Read-HttpRequest -Stream $stream
            if ($null -eq $req) {
                $client.Close()
                continue
            }

            $method = $req.Method
            $path = $req.Path

            if ($method -eq 'GET' -and ($path -eq '/' -or $path -eq '/index.html')) {
                $htmlBytes = [System.IO.File]::ReadAllBytes($IndexFile)
                Send-HttpResponse -Stream $stream -StatusCode 200 -StatusText 'OK' -ContentType 'text/html; charset=utf-8' -BodyBytes $htmlBytes
            }
            elseif ($method -eq 'GET' -and $path -eq '/api/health') {
                Send-JsonResponse -Stream $stream -StatusCode 200 -StatusText 'OK' -Payload @{ ok = $true; port = $Port }
            }
            elseif ($method -eq 'POST' -and $path -eq '/api/admin/verify') {
                $payload = $JsonSerializer.DeserializeObject($req.Body)
                $pin = if ($null -ne $payload -and $payload.ContainsKey('pin')) { [string]$payload['pin'] } else { '' }
                if ($pin.Trim() -ceq $AdminPasscode) {
                    Send-JsonResponse -Stream $stream -StatusCode 200 -StatusText 'OK' -Payload @{ ok = $true }
                } else {
                    Send-JsonResponse -Stream $stream -StatusCode 401 -StatusText 'Unauthorized' -Payload @{ ok = $false; error = 'Invalid passcode' }
                }
            }
            elseif ($method -eq 'GET' -and $path -eq '/api/complaints') {
                $items = Read-ComplaintsStore
                $publicList = New-Object System.Collections.ArrayList
                foreach ($it in $items) {
                    [void]$publicList.Add((ConvertTo-PublicComplaint -Item $it))
                }
                Send-JsonResponse -Stream $stream -StatusCode 200 -StatusText 'OK' -Payload @{ complaints = $publicList.ToArray() }
            }
            elseif ($method -eq 'POST' -and $path -eq '/api/complaints') {
                $payload = $JsonSerializer.DeserializeObject($req.Body)
                if ($null -eq $payload -or [string]::IsNullOrWhiteSpace($payload['id']) -or [string]::IsNullOrWhiteSpace($payload['subject'])) {
                    Send-JsonResponse -Stream $stream -StatusCode 400 -StatusText 'Bad Request' -Payload @{ error = 'Invalid complaint payload' }
                } else {
                    $rawOwnerToken = if ($payload.ContainsKey('ownerToken')) { [string]$payload['ownerToken'] } else { '' }
                    [void]$payload.Remove('ownerToken')
                    $payload['status'] = 'Pending'
                    $payload['remarks'] = ''
                    $payload['ownerTokenHash'] = if ([string]::IsNullOrWhiteSpace($rawOwnerToken)) { '' } else { Get-Sha256Hex -Text $rawOwnerToken.Trim() }

                    $items = New-Object System.Collections.ArrayList
                    foreach ($existing in (Read-ComplaintsStore)) {
                        [void]$items.Add($existing)
                    }
                    $items.Insert(0, $payload)
                    Write-ComplaintsStore -Items $items.ToArray()
                    Send-JsonResponse -Stream $stream -StatusCode 201 -StatusText 'Created' -Payload @{ complaint = (ConvertTo-PublicComplaint -Item $payload) }
                }
            }
            elseif ($method -eq 'POST' -and $path -eq '/api/complaints/reset') {
                if (-not (Test-AdminAuthorized -Headers $req.Headers)) {
                    Send-JsonResponse -Stream $stream -StatusCode 401 -StatusText 'Unauthorized' -Payload @{ error = 'Admin authorization required' }
                    continue
                }
                $resetItems = Get-DefaultComplaints
                if (-not [string]::IsNullOrWhiteSpace($req.Body)) {
                    $payload = $JsonSerializer.DeserializeObject($req.Body)
                    if ($null -ne $payload -and $null -ne $payload['complaints']) {
                        $resetItems = @($payload['complaints'])
                    }
                }
                Write-ComplaintsStore -Items $resetItems
                Send-JsonResponse -Stream $stream -StatusCode 200 -StatusText 'OK' -Payload @{ complaints = @($resetItems) }
            }
            elseif ($path -match '^/api/complaints/([^/]+)$') {
                $targetId = [System.Uri]::UnescapeDataString($matches[1])
                $items = @(Read-ComplaintsStore)

                if ($method -eq 'PATCH') {
                    if (-not (Test-AdminAuthorized -Headers $req.Headers)) {
                        Send-JsonResponse -Stream $stream -StatusCode 401 -StatusText 'Unauthorized' -Payload @{ error = 'Admin authorization required' }
                        continue
                    }
                    $payload = $JsonSerializer.DeserializeObject($req.Body)
                    $found = $false
                    for ($i = 0; $i -lt $items.Count; $i++) {
                        if ($items[$i]['id'] -eq $targetId) {
                            if ($payload.ContainsKey('status')) { $items[$i]['status'] = $payload['status'] }
                            if ($payload.ContainsKey('remarks')) { $items[$i]['remarks'] = $payload['remarks'] }
                            if ($payload.ContainsKey('history')) { $items[$i]['history'] = $payload['history'] }
                            $found = $true
                            $updated = $items[$i]
                            break
                        }
                    }
                    if ($found) {
                        Write-ComplaintsStore -Items $items
                        Send-JsonResponse -Stream $stream -StatusCode 200 -StatusText 'OK' -Payload @{ complaint = (ConvertTo-PublicComplaint -Item $updated) }
                    } else {
                        Send-JsonResponse -Stream $stream -StatusCode 404 -StatusText 'Not Found' -Payload @{ error = 'Complaint not found' }
                    }
                }
                elseif ($method -eq 'DELETE') {
                    $targetItem = $null
                    foreach ($it in $items) {
                        if ($it['id'] -eq $targetId) {
                            $targetItem = $it
                            break
                        }
                    }
                    if ($null -eq $targetItem) {
                        Send-JsonResponse -Stream $stream -StatusCode 404 -StatusText 'Not Found' -Payload @{ error = 'Complaint not found' }
                        continue
                    }

                    $isAdmin = Test-AdminAuthorized -Headers $req.Headers
                    if (-not $isAdmin) {
                        $ownerToken = if ($req.Headers.ContainsKey('x-owner-token')) { [string]$req.Headers['x-owner-token'] } else { '' }
                        $providedHash = if ([string]::IsNullOrWhiteSpace($ownerToken)) { '' } else { Get-Sha256Hex -Text $ownerToken.Trim() }
                        $storedHash = if ($targetItem.ContainsKey('ownerTokenHash')) { [string]$targetItem['ownerTokenHash'] } else { '' }
                        if ([string]::IsNullOrEmpty($storedHash) -or $providedHash -ne $storedHash) {
                            Send-JsonResponse -Stream $stream -StatusCode 403 -StatusText 'Forbidden' -Payload @{ error = 'Only the complaint submitter or an admin can remove this complaint' }
                            continue
                        }
                        if ($targetItem['status'] -ne 'Pending') {
                            Send-JsonResponse -Stream $stream -StatusCode 403 -StatusText 'Forbidden' -Payload @{ error = 'Only pending complaints can be withdrawn by the submitter' }
                            continue
                        }
                    }

                    $remainingList = New-Object System.Collections.ArrayList
                    foreach ($item in $items) {
                        if ($item['id'] -ne $targetId) {
                            [void]$remainingList.Add($item)
                        }
                    }
                    Write-ComplaintsStore -Items $remainingList.ToArray()
                    Send-JsonResponse -Stream $stream -StatusCode 200 -StatusText 'OK' -Payload @{ deleted = $targetId }
                }
                else {
                    Send-JsonResponse -Stream $stream -StatusCode 405 -StatusText 'Method Not Allowed' -Payload @{ error = 'Method not allowed' }
                }
            }
            else {
                Send-JsonResponse -Stream $stream -StatusCode 404 -StatusText 'Not Found' -Payload @{ error = 'Route not found' }
            }
        }
        catch {
            try {
                Send-JsonResponse -Stream $stream -StatusCode 500 -StatusText 'Internal Server Error' -Payload @{ error = $_.Exception.Message }
            } catch {}
        }
        finally {
            $client.Close()
        }
    }
}
finally {
    $listener.Stop()
}
