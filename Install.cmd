@echo off
setlocal DisableDelayedExpansion
set "EB_INSTALLER=%~f0"
for /f "tokens=2 delims=:" %%C in ('chcp') do set "EB_CP=%%C"
chcp 65001 >nul
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoLogo -NoProfile -Command ^
  "$package = [IO.Path]::GetDirectoryName($env:EB_INSTALLER);" ^
  "$ErrorActionPreference = 'Stop';" ^
  "function CheckClosed {" ^
  "    if (Get-Process -Name EndlessBounty -ErrorAction SilentlyContinue) { throw 'Сначала закройте игру.' };" ^
  "};" ^
  "function Digest($path) {" ^
  "    if (!(Test-Path -LiteralPath $path -PathType Leaf)) { throw \"Не найден файл $path\" };" ^
  "    $sha = [Security.Cryptography.SHA256]::Create();" ^
  "    $stream = [IO.File]::OpenRead($path);" ^
  "    try { [BitConverter]::ToString($sha.ComputeHash($stream)).Replace('-','') }" ^
  "    finally { $stream.Dispose(); $sha.Dispose() };" ^
  "};" ^
  "function FindGame {" ^
  "    $dirs = @(\"${env:ProgramFiles(x86)}\Steam\");" ^
  "    try { $steam = [Microsoft.Win32.Registry]::GetValue('HKEY_CURRENT_USER\Software\Valve\Steam','SteamPath',$null) } catch { $steam = $null };" ^
  "    if ($steam) { $dirs += $steam };" ^
  "    foreach ($dir in @($dirs)) {" ^
  "        $vdf = \"$dir\steamapps\libraryfolders.vdf\";" ^
  "        if ([IO.File]::Exists($vdf)) {" ^
  "            foreach ($line in [IO.File]::ReadLines($vdf)) {" ^
  "                if ($line -match '\x22path\x22\s+\x22([a-z]:\\[^\x22]+)\x22') { $dirs += $Matches[1].Replace('\\','\') };" ^
  "            };" ^
  "        };" ^
  "    };" ^
  "    foreach ($dir in $dirs) {" ^
  "        $p = \"$dir\steamapps\common\Endless Bounty\EndlessBounty-1.0-pc\";" ^
  "        if ([IO.File]::Exists(\"$p\EndlessBounty.exe\")) { return $p };" ^
  "    };" ^
  "};" ^
  "try {" ^
  "    Write-Host 'Endless Bounty | Русификатор 1.1';" ^
  "    $mode = Read-Host '1 — установить, 2 — удалить, 0 — выйти';" ^
  "    if ($mode -notin '1','2') { exit 0 };" ^
  "    $auto = FindGame;" ^
  "    if ($auto) { Write-Host \"Найдена игра в $auto\" };" ^
  "    $root = (Read-Host 'Укажите папку с EndlessBounty.exe или нажмите Enter для найденной игры').Trim().Trim([char]34);" ^
  "    if (!$root) { $root = $auto };" ^
  "    if ($root -notmatch '^[A-Za-z]:[\\/]') { throw 'Укажите полный путь к папке игры.' };" ^
  "    $root = [IO.Path]::GetFullPath($root).TrimEnd('\');" ^
  "    if ([IO.File]::Exists(\"$root\EndlessBounty-1.0-pc\EndlessBounty.exe\")) { $root += '\EndlessBounty-1.0-pc' };" ^
  "    $rel = 'game\tl\russian';" ^
  "    $dst = \"$root\$rel\";" ^
  "    $src = \"$package\$rel\";" ^
  "    if ($src -eq $dst) { throw 'Распакуйте перевод вне игры.' };" ^
  "    foreach ($p in @($root,\"$root\game\",\"$root\game\tl\",$dst,\"$root\EndlessBounty-RU-Backup\")) {" ^
  "        if ((Test-Path -LiteralPath $p) -and ((Get-Item -LiteralPath $p -Force).Attributes -band [IO.FileAttributes]::ReparsePoint)) { throw \"Обнаружена ссылка $p\" };" ^
  "    };" ^
  "    Write-Host \"Выбрана папка $root\";" ^
  "    if ((Read-Host 'Для подтверждения введите 1') -ne '1') { exit 0 };" ^
  "    CheckClosed;" ^
  "    if ((Digest \"$root\EndlessBounty.exe\") -ne '559D5CA234A68BAC5A9B1130F9EC73512C1A20178DAF0CE04154CBE83DCD32FE' -or" ^
  "        (Digest \"$root\game\archive.rpa\") -ne 'F76A9AE2271616BF9A3EA1F998E99B7E006BDAEAD26BC0FDC38148F6EC309B27') { throw 'Нужна оригинальная Steam-сборка 5387011.' };" ^
  "    $hashes = @{" ^
  "        'eb_ru.json' = '36B309DA73B17903B068E78DA3BF3058649765962A578013CA8A7E018695EB96';" ^
  "        'eb_ru.rpy' = '007F3012662BD7283549902145EAD3A460186A6AA909A40D3C1916DCF93FFB6E';" ^
  "    };" ^
  "    $names = @('eb_ru.json','eb_ru.rpy','eb_ru.rpyc');" ^
  "    $existing = @($names | Where-Object { Test-Path -LiteralPath \"$dst\$_\" });" ^
  "    if ($mode -eq '1') {" ^
  "        if ($existing.Count) { throw 'Найден перевод. Сначала удалите его через пункт 2.' };" ^
  "        foreach ($n in $hashes.Keys) { if ((Digest \"$src\$n\") -ne $hashes[$n]) { throw \"Повреждён файл $n\" } };" ^
  "        [void][IO.Directory]::CreateDirectory($dst);" ^
  "        CheckClosed;" ^
  "        $added = @();" ^
  "        try {" ^
  "            foreach ($n in $hashes.Keys) {" ^
  "                [IO.File]::Copy(\"$src\$n\",\"$dst\$n\");" ^
  "                $added += $n;" ^
  "                if ((Digest \"$dst\$n\") -ne $hashes[$n]) { throw \"Ошибка проверки $n\" };" ^
  "            };" ^
  "        } catch {" ^
  "            foreach ($n in $added) { [IO.File]::Delete(\"$dst\$n\") };" ^
  "            throw;" ^
  "        };" ^
  "        Write-Host 'Перевод установлен. Запустите игру через Steam.';" ^
  "    } else {" ^
  "        if (!$existing.Count) { throw 'Файлы перевода не найдены.' };" ^
  "        $backup = \"$root\EndlessBounty-RU-Backup\$(Get-Date -Format yyyyMMdd-HHmmss-fff)\$rel\";" ^
  "        if (Test-Path -LiteralPath $backup) { throw 'Повторите попытку через секунду.' };" ^
  "        $before = @{};" ^
  "        foreach ($n in $existing) {" ^
  "            if ((Get-Item -LiteralPath \"$dst\$n\" -Force).Attributes -band [IO.FileAttributes]::ReparsePoint) { throw \"Ссылка вместо файла $n\" };" ^
  "            $before[$n] = Digest \"$dst\$n\";" ^
  "            if ($hashes[$n] -and $before[$n] -ne $hashes[$n] -and !($n -eq 'eb_ru.json' -and $before[$n] -eq '9FC0CA1CDEEC766F8D46B54D93DA53AFE77868351420BE467A5D4E8298F6A2FD')) { throw \"Файл $n изменён. Сохраните его отдельно и удалите перевод вручную.\" };" ^
  "        };" ^
  "        [void][IO.Directory]::CreateDirectory($backup);" ^
  "        foreach ($n in $existing) {" ^
  "            [IO.File]::Copy(\"$dst\$n\",\"$backup\$n\");" ^
  "            if ((Digest \"$backup\$n\") -ne $before[$n]) { throw \"Ошибка резервного копирования $n\" };" ^
  "        };" ^
  "        CheckClosed;" ^
  "        $removed = @();" ^
  "        try {" ^
  "            foreach ($n in $existing) {" ^
  "                if ((Digest \"$dst\$n\") -ne $before[$n]) { throw \"Изменился файл $n\" };" ^
  "                [IO.File]::Delete(\"$dst\$n\");" ^
  "                $removed += $n;" ^
  "            };" ^
  "        } catch {" ^
  "            foreach ($n in $removed) { [IO.File]::Copy(\"$backup\$n\",\"$dst\$n\") };" ^
  "            throw;" ^
  "        };" ^
  "        Write-Host \"Перевод удалён. Копия сохранена в $backup\";" ^
  "    };" ^
  "} catch { Write-Host $_.Exception.Message -ForegroundColor Red; exit 1 };" ^
  "exit 0;"
set "result=%errorlevel%"
echo Нажмите любую клавишу для выхода.
pause >nul
if defined EB_CP chcp %EB_CP% >nul
exit /b %result%
