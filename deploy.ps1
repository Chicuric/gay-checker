# Деплой gay-checker на GitHub Pages
$ProgressPreference = "SilentlyContinue"

$cred = "protocol=https`nhost=github.com`n`n" | git credential fill
$token = ($cred | Select-String "^password=").Line.Substring(9)
$user = "Chicuric"
$repo = "gay-checker"
$h = @{ Authorization = "token $token"; Accept = "application/vnd.github+json"; "User-Agent" = "deploy" }

# 1) есть ли репа?
$exists = $false
try {
    Invoke-RestMethod -Uri "https://api.github.com/repos/$user/$repo" -Headers $h | Out-Null
    $exists = $true
} catch { $exists = $false }

if (-not $exists) {
    $body = [System.Text.Encoding]::UTF8.GetBytes((@{ name=$repo; description="Gay-Checker 3000"; auto_init=$false } | ConvertTo-Json))
    try {
        Invoke-RestMethod -Method Post -Uri "https://api.github.com/user/repos" -Headers $h `
            -ContentType "application/json; charset=utf-8" -Body $body | Out-Null
        Write-Output "REPO CREATED"
    } catch {
        Write-Output "CREATE FAIL: $($_.Exception.Message)"
        try { $sr = New-Object IO.StreamReader($_.Exception.Response.GetResponseStream()); Write-Output $sr.ReadToEnd().Substring(0,300) } catch {}
    }
} else { Write-Output "repo already exists" }

# 2) git push
$dir = "F:\project\gay-checker"
cmd /c "cd /d $dir && git init -b main 2>nul & git add -A & git -c user.name=Chicuric -c user.email=gl87875785@gmail.com commit -m ""gay-checker v1"" 2>&1 & git remote remove origin 2>nul & git remote add origin https://github.com/$user/$repo.git & git push -u origin main --force 2>&1"
Write-Output "PUSH DONE"

# 3) Pages
try {
    $pb = [System.Text.Encoding]::UTF8.GetBytes('{"source":{"branch":"main","path":"/"}}')
    Invoke-RestMethod -Method Post -Uri "https://api.github.com/repos/$user/$repo/pages" -Headers $h `
        -ContentType "application/json" -Body $pb | Out-Null
    Write-Output "PAGES ENABLED"
} catch {
    Write-Output "pages (maybe already on): $($_.Exception.Message)"
}

# 4) URL
Start-Sleep -Seconds 15
try {
    $p = Invoke-RestMethod -Uri "https://api.github.com/repos/$user/$repo/pages" -Headers $h
    Write-Output "URL: $($p.html_url)  status=$($p.status)"
} catch {
    Write-Output "status fail: $($_.Exception.Message)"
}
