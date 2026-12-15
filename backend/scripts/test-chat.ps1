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
  $noAuth = Get-HttpStatus { Invoke-RestMethod -Uri "$base/conversations" -Method Get }
  Write-Output "1. GET /conversations (no token): status=$($noAuth.status)"
  if ($noAuth.status -ne 401) { throw "Expected 401" }

  # 2. Login kupu_ungu & mentari_pagi (non-teman)
  $loginKupu = Invoke-RestMethod -Uri "$base/auth/login" -Method Post -ContentType 'application/json' -Body '{"identifier":"kupu_ungu","password":"Immuno123"}'
  $hKupu = @{ Authorization = "Bearer $($loginKupu.data.token)" }

  $loginMentari = Invoke-RestMethod -Uri "$base/auth/login" -Method Post -ContentType 'application/json' -Body '{"identifier":"mentari_pagi","password":"Immuno123"}'
  $hMentari = @{ Authorization = "Bearer $($loginMentari.data.token)" }

  # 3. GET /conversations & GET /conversations/unread-count
  $convList = Invoke-RestMethod -Uri "$base/conversations" -Method Get -Headers $hKupu
  $remConv = $convList.data.conversations | Where-Object { $_.peer.username -eq 'rembulan' } | Select-Object -First 1
  $senConv = $convList.data.conversations | Where-Object { $_.peer.username -eq 'senja_tenang' } | Select-Object -First 1
  if (-not $remConv -or -not $senConv) { throw "Seeded conversations missing" }
  $unreadBefore = (Invoke-RestMethod -Uri "$base/conversations/unread-count" -Method Get -Headers $hKupu).data.unreadCount
  Write-Output "2. GET /conversations OK (count=$($convList.data.conversations.Count)), unreadBefore=$unreadBefore"

  # 4. POST /conversations dengan teman (rembulan) -> 200, dengan non-teman (mentari_pagi) -> 403
  $convSame = Invoke-RestMethod -Uri "$base/conversations" -Method Post -Headers $hKupu -ContentType 'application/json' -Body "{`"userId`":`"$($remConv.peer.id)`"}"
  if ($convSame.data.conversation.id -ne $remConv.id) { throw "Expected existing conversation id" }

  $searchMentari = Invoke-RestMethod -Uri "$base/users/search?q=mentari" -Method Get -Headers $hKupu
  $mentariId = ($searchMentari.data.users | Where-Object { $_.username -eq 'mentari_pagi' } | Select-Object -First 1).id
  $nonFriendConv = Get-HttpStatus { Invoke-RestMethod -Uri "$base/conversations" -Method Post -Headers $hKupu -ContentType 'application/json' -Body "{`"userId`":`"$mentariId`"}" }
  Write-Output "3. POST /conversations: friend=OK, nonFriend=$($nonFriendConv.status)"
  if ($nonFriendConv.status -ne 403) { throw "Expected 403 for non-friend" }

  # 5. GET /conversations/:id/messages oleh bukan peserta -> 403
  $outsider = Get-HttpStatus { Invoke-RestMethod -Uri "$base/conversations/$($remConv.id)/messages" -Method Get -Headers $hMentari }
  Write-Output "4. GET messages outsider: status=$($outsider.status)"
  if ($outsider.status -ne 403) { throw "Expected 403 for outsider" }

  # 6. GET /conversations/:id/messages oleh kupu_ungu -> menandai terbaca & unread-count turun
  $msgs = Invoke-RestMethod -Uri "$base/conversations/$($remConv.id)/messages" -Method Get -Headers $hKupu
  $unreadAfter = (Invoke-RestMethod -Uri "$base/conversations/unread-count" -Method Get -Headers $hKupu).data.unreadCount
  Write-Output "5. GET messages OK (count=$($msgs.data.messages.Count)), unreadAfter=$unreadAfter"
  if ($unreadAfter -ge $unreadBefore -and $unreadBefore -gt 0) { throw "Expected unreadCount to decrease" }

  # 7. POST /conversations/:id/messages: pesan kosong -> 400, terlalu panjang (>1000) -> 400, valid -> 201
  $emptyMsg = Get-HttpStatus { Invoke-RestMethod -Uri "$base/conversations/$($remConv.id)/messages" -Method Post -Headers $hKupu -ContentType 'application/json' -Body '{"content":"   "}' }
  $longText = 'a' * 1001
  $longMsg = Get-HttpStatus { Invoke-RestMethod -Uri "$base/conversations/$($remConv.id)/messages" -Method Post -Headers $hKupu -ContentType 'application/json' -Body "{`"content`":`"$longText`"}" }
  $sentMsg = Invoke-RestMethod -Uri "$base/conversations/$($remConv.id)/messages" -Method Post -Headers $hKupu -ContentType 'application/json' -Body '{"content":"Tes pesan baru"}'
  Write-Output "6. POST messages: empty=$($emptyMsg.status), tooLong=$($longMsg.status), validId=$($sentMsg.data.message.id)"
  if ($emptyMsg.status -ne 400 -or $longMsg.status -ne 400) { throw "Expected 400 for empty/long message" }

  # 8. Blokir menolak kirim pesan -> 403 (pakai Block sementara di DB agar pertemanan seed tetap utuh)
  Push-Location 'd:\SEMESTER-5\Pemograman-Mobile\IMMUNO\backend'
  node -e "const { PrismaClient } = require('@prisma/client'); const { PrismaMariaDb } = require('@prisma/adapter-mariadb'); require('dotenv/config'); const u = new URL(process.env.DATABASE_URL); const p = new PrismaClient({ adapter: new PrismaMariaDb({ host: u.hostname, port: Number(u.port||3306), user: u.username, password: u.password, database: u.pathname.slice(1) }) }); (async () => { await p.block.create({ data: { blockerId: '$($senConv.peer.id)', blockedId: '$($loginKupu.data.user.id)' } }); await p.`$disconnect(); })();"
  Pop-Location

  $blockedSend = Get-HttpStatus { Invoke-RestMethod -Uri "$base/conversations/$($senConv.id)/messages" -Method Post -Headers $hKupu -ContentType 'application/json' -Body '{"content":"Harus ditolak"}' }
  Write-Output "7. POST message while blocked: status=$($blockedSend.status)"
  if ($blockedSend.status -ne 403) { throw "Expected 403 while blocked" }

  # Cleanup block + test messages
  Push-Location 'd:\SEMESTER-5\Pemograman-Mobile\IMMUNO\backend'
  node -e "const { PrismaClient } = require('@prisma/client'); const { PrismaMariaDb } = require('@prisma/adapter-mariadb'); require('dotenv/config'); const u = new URL(process.env.DATABASE_URL); const p = new PrismaClient({ adapter: new PrismaMariaDb({ host: u.hostname, port: Number(u.port||3306), user: u.username, password: u.password, database: u.pathname.slice(1) }) }); (async () => { await p.block.deleteMany({ where: { blockerId: '$($senConv.peer.id)', blockedId: '$($loginKupu.data.user.id)' } }); await p.message.deleteMany({ where: { content: { in: ['Tes pesan baru', 'Harus ditolak'] } } }); await p.`$disconnect(); })();"
  Pop-Location

  Write-Output "ALL_CHAT_API_TESTS_PASSED"
} finally {
  if ($startedServer -and $serverProc -and -not $serverProc.HasExited) {
    Stop-Process -Id $serverProc.Id -Force
  }
}
