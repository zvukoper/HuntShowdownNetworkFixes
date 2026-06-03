# fixing_hunt.ps1 – Hunt: Showdown Fixes
# Запускается от имени администратора

$ErrorActionPreference = "Stop"
$Host.UI.RawUI.WindowTitle = "Hunt: Showdown Fixes"

# Функция ожидания любой клавиши (кириллица корректна)
function Pause-AnyKey {
    Write-Host "Нажмите любую клавишу для продолжения..." -ForegroundColor Yellow
    $null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
}

# 1. Сообщение перед тестами
Write-Host "Исправление сетевых проблем в Hunt Showdown..." -ForegroundColor Green
Write-Host "==================================" -ForegroundColor Green
Write-Host " " -ForegroundColor Green
Write-Host "Установленные сервисы запрета будут отключены."
Write-Host "Дождитесь завершения тестов. Запомните вариант запрета, в котором меньше всего красных ошибок."
Write-Host "В конце теста покажет название самого успешного bat файла."
Write-Host "Например: Best config: general (FAKE TLS AUTO ALT3).bat"
Write-Host "Тест запустится через 7 секунд. После тестов нажмите что-нибудь для продолжения." -ForegroundColor Cyan
Start-Sleep -Seconds 7

# 2. Запуск run_tests.bat (лежит в той же папке)
$runTests = Join-Path $PSScriptRoot "run_tests.bat"
if (Test-Path $runTests) {
    Write-Host "Запуск run_tests.bat..." -ForegroundColor Green
    Start-Process -FilePath $runTests -Wait -NoNewWindow
} else {
    Write-Warning "Файл run_tests.bat не найден в $PSScriptRoot"
}
Pause-AnyKey

# 3. Определение пути к Steam через реестр
$steamPath = $null
try {
    $steamPath = (Get-ItemProperty -Path "HKCU:\Software\Valve\Steam" -Name "SteamPath" -ErrorAction Stop).SteamPath
} catch {
    $altPaths = @(
        "HKLM:\Software\WOW6432Node\Valve\Steam",
        "HKLM:\Software\Valve\Steam"
    )
    foreach ($p in $altPaths) {
        try {
            $steamPath = (Get-ItemProperty -Path $p -Name "InstallPath" -ErrorAction Stop).InstallPath
            if ($steamPath) { break }
        } catch {}
    }
}

if (-not $steamPath) {
    Write-Host "Не удалось определить путь установки Steam. Дальнейшие шаги могут не выполниться." -ForegroundColor Red
} else {
    Write-Host "Steam найден: $steamPath" -ForegroundColor Green

    # 4. Удаление двух папок
    $easyAntiCheat = Join-Path $steamPath "steamapps\common\Hunt Showdown\EasyAntiCheat"
    $shaders = Join-Path $steamPath "steamapps\common\Hunt Showdown 1896\USER\Shaders"

    Write-Host "Удаление папки EasyAntiCheat..." -ForegroundColor Yellow
    Remove-Item -Path $easyAntiCheat -Recurse -Force -ErrorAction SilentlyContinue

    Write-Host "Удаление папки Shaders..." -ForegroundColor Yellow
    Remove-Item -Path $shaders -Recurse -Force -ErrorAction SilentlyContinue

    Write-Host "Папки удалены (если существовали)." -ForegroundColor Green
}

# 5. Открытие свойств игры в Steam
Write-Host "Нажмите любую клавишу, откроется Steam, выполните проверку целостности файлов игры." -ForegroundColor Cyan
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")
Start-Process "steam://gameproperties/594650"

# 6. Сетевая очистка (после нажатия клавиши)
Write-Host "Нажмите любую клавишу для выполнения сетевой очистки." -ForegroundColor Cyan
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")

Write-Host "Выполняется netsh winsock reset..." -ForegroundColor Yellow
netsh winsock reset

Write-Host "Выполняется ipconfig /flushdns..." -ForegroundColor Yellow
ipconfig /flushdns

Write-Host "Выполняется netsh int ip reset..." -ForegroundColor Yellow
netsh int ip reset

Write-Host "Базовая сетевая очистка завершена." -ForegroundColor Green

# 7. Дополнительные сетевые команды
$choice = Read-Host "Выполнить дополнительные сетевые команды? (ipconfig /release, /renew, сбросы интерфейсов) [Y/N]"
if ($choice -eq "Y" -or $choice -eq "y") {
    Write-Host "ipconfig /release..." -ForegroundColor Yellow
    ipconfig /release

    Write-Host "ipconfig /renew..." -ForegroundColor Yellow
    ipconfig /renew

    Write-Host "netsh interface ipv4 reset..." -ForegroundColor Yellow
    netsh interface ipv4 reset

    Write-Host "netsh interface ipv6 reset..." -ForegroundColor Yellow
    netsh interface ipv6 reset

    Write-Host "netsh interface tcp reset..." -ForegroundColor Yellow
    netsh interface tcp reset

    Write-Host "Дополнительная сетевая очистка завершена." -ForegroundColor Green
} else {
    Write-Host "Дополнительные команды пропущены." -ForegroundColor Yellow
}

# 8. Инструкция перед перезагрузкой
Write-Host "`nПосле перезагрузки:" -ForegroundColor Red
Write-Host "1) Попробуйте запустить игру и подключиться без запуска запрета" -ForegroundColor Green
Write-Host "2) Если не подключится, запустите запрет (или установите службу), имя который вы записали после успешного теста." -ForegroundColor Green
Write-Host "3) Если с запретом не получается, попробуйте разные комбинации настроек" -ForegroundColor Green
Write-Host "   4. Game Filter" -ForegroundColor Green
Write-Host "   5. IPSet Filter" -ForegroundColor Green
Write-Host "   в файле папки запрета service.bat`n" -ForegroundColor Green
Write-Host "4) Попробуйте выключить антивирус и файервол и повторить подключение запрета и игры." -ForegroundColor Green

# 9. Запрос перезагрузки
$reboot = Read-Host "Перезагрузить компьютер сейчас? [Y/N]"
if ($reboot -eq "Y" -or $reboot -eq "y") {
    Write-Host "Компьютер будет перезагружен через 5 секунд..." -ForegroundColor Red
    Start-Sleep -Seconds 5
    Restart-Computer -Force
} else {
    Write-Host "Перезагрузка отменена. Закройте окно вручную." -ForegroundColor Yellow
}

# Конец скрипта