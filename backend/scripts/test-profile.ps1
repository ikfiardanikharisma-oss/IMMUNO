$ErrorActionPreference = 'Stop'
$base = 'http://localhost:3000/api/v1'
$startedServer = $false
$serverProc = $null

function Get-HttpStatus($scriptBlock) {
  try {
    $res = & $scriptBlock
    return @{ status = 200; body = $res }
  } catch {
    $resp = $_.Exception.Response
    $status = if ($resp) { [int]$resp.StatusCode } else { 0 }
    return @{ status = $status }
  }
}

try {
  $health = Get-HttpStatus { Invoke-RestMethod -Uri "$base/health" -Method Get }
  if ($health.status -ne 200) {
    $serverProc = Start-Process -FilePath 'cmd.exe' -ArgumentList '/c', 'npm run dev' -WorkingDirectory 'd:\SEMESTER-5\Pemograman-Mobile\IMMUNO\backend' -PassThru -NoNewWindow
    $startedServer = $true
    for ($i = 0; $i -lt 30; $i++) {
      Start-Sleep -Milliseconds 400
      $h = Get-HttpStatus { Invoke-RestMethod -Uri "$base/health" -Method Get }
      if ($h.status -eq 200) { break }
    }
  }

  # 1. Tanpa token -> 401
  $noAuth = Get-HttpStatus { Invoke-RestMethod -Uri "$base/users/me" -Method Patch -ContentType 'application/json' -Body '{"city":"Jakarta"}' }
  Write-Output "1. PATCH /users/me (no token): status=$($noAuth.status)"
  if ($noAuth.status -ne 401) { throw "Expected 401" }

  # 2. Login kupu_ungu & simpan nilai awal
  $login = Invoke-RestMethod -Uri "$base/auth/login" -Method Post -ContentType 'application/json' -Body '{"identifier":"kupu_ungu","password":"Immuno123"}'
  $headers = @{ Authorization = "Bearer $($login.data.token)" }
  $meBefore = (Invoke-RestMethod -Uri "$base/auth/me" -Method Get -Headers $headers).data.user

  # 3. PATCH /users/me valid (city + conditions)
  $updated = Invoke-RestMethod -Uri "$base/users/me" -Method Patch -Headers $headers -ContentType 'application/json' -Body '{"city":"Surabaya","conditions":["LUPUS","HASHIMOTO"]}'
  Write-Output "2. PATCH /users/me valid: city=$($updated.data.user.city), conditions=$($updated.data.user.conditions -join ',')"
  if ($updated.data.user.city -ne 'Surabaya' -or $updated.data.user.conditions.Count -ne 2) {
    throw "Profile update did not apply"
  }

  # 4. Cek GET /auth/me konsisten
  $meAfter = (Invoke-RestMethod -Uri "$base/auth/me" -Method Get -Headers $headers).data.user
  if ($meAfter.city -ne 'Surabaya') { throw "GET /auth/me mismatch" }

  # 5. Validasi gagal: body kosong -> 400, kondisi tidak dikenal -> 400
  $emptyBody = Get-HttpStatus { Invoke-RestMethod -Uri "$base/users/me" -Method Patch -Headers $headers -ContentType 'application/json' -Body '{}' }
  $badCond = Get-HttpStatus { Invoke-RestMethod -Uri "$base/users/me" -Method Patch -Headers $headers -ContentType 'application/json' -Body '{"conditions":["TIDAK_ADA"]}' }
  Write-Output "3. Validation failures: empty=$($emptyBody.status), badCondition=$($badCond.status)"
  if ($emptyBody.status -ne 400 -or $badCond.status -ne 400) { throw "Expected 400 for invalid payloads" }

  # 6. Pulihkan nilai awal
  $restoreBody = @{
    city = $meBefore.city
    conditions = @($meBefore.conditions)
  } | ConvertTo-Json -Compress
  Invoke-RestMethod -Uri "$base/users/me" -Method Patch -Headers $headers -ContentType 'application/json' -Body $restoreBody | Out-Null

  Write-Output "ALL_PROFILE_PATCH_TESTS_PASSED"
} finally {
  if ($startedServer -and $serverProc -and -not $serverProc.HasExited) {
    Stop-Process -Id $serverProc.Id -Force
  }
}
