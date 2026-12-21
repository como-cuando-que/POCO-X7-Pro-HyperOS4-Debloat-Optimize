param(
    [string]$Serial = "",
    [ValidateSet("es", "en")]
    [string]$Lang = "es"
)

$script:SelectedSerial = $Serial
$script:CurrentLang = $Lang
$script:Script01 = Join-Path $PSScriptRoot "01_limpieza_y_optimizacion_hos4_eea_evonix.ps1"
$script:Script02 = Join-Path $PSScriptRoot "02_revertir_optimizaciones_hos4_eea.ps1"

function T {
    param([string]$Es, [string]$En)
    if ($script:CurrentLang -eq "en") { return $En }
    return $Es
}

function Get-AdbArgs {
    if ($script:SelectedSerial) { return @("-s", $script:SelectedSerial) }
    return @()
}

function Read-MenuInput {
    param([string]$Prompt)
    if ([Console]::IsInputRedirected) {
        Write-Host "${Prompt}: " -NoNewline
        $val = [Console]::In.ReadLine()
    } else {
        $val = Read-Host $Prompt
    }
    if ($null -eq $val) { return $null }
    return $val.Trim()
}

function Pause-Return {
    param([string]$Message = "")
    if (-not $Message) {
        $Message = T "Presiona ENTER para volver al menu principal" "Press ENTER to return to the main menu"
    }
    Write-Host ""
    $null = Read-MenuInput $Message
}

function Confirm-Action {
    param([string]$Prompt = "")
    if (-not $Prompt) {
        $Prompt = T "Deseas continuar? (S/N)" "Do you want to continue? (Y/N)"
    }
    $ans = Read-MenuInput $Prompt
    if ($null -eq $ans) { return $false }
    return ($ans -match '^(s|si|y|yes)$')
}

function Get-ConnectedDevices {
    if (-not (Get-Command adb -ErrorAction SilentlyContinue)) { return @() }
    $lines = & adb devices -l 2>$null
    $result = @()
    foreach ($line in $lines) {
        if ($line -match '^(\S+)\s+(device|unauthorized|offline)(.*)$') {
            $result += [PSCustomObject]@{
                Serial = $matches[1]
                State  = $matches[2]
                Info   = $matches[3].Trim()
            }
        }
    }
    return $result
}

function Get-DeviceStatus {
    $status = [ordered]@{
        AdbOk        = $false
        DeviceOk     = $false
        RootOk       = $false
        MultiDevices = $false
        DeviceLabel  = T "No conectado" "Not connected"
        ErrorMsg     = ""
    }

    if (-not (Get-Command adb -ErrorAction SilentlyContinue)) {
        $status.ErrorMsg = T "No se encontro 'adb' en el PATH (instala Android Platform-Tools)." "'adb' was not found in PATH (install Android Platform-Tools)."
        return [PSCustomObject]$status
    }
    $status.AdbOk = $true

    $devices = @(Get-ConnectedDevices)
    $readyDevices = @($devices | Where-Object { $_.State -eq "device" })

    if ($script:SelectedSerial) {
        $match = $devices | Where-Object { $_.Serial -eq $script:SelectedSerial } | Select-Object -First 1
        if (-not $match -or $match.State -ne "device") {
            $status.DeviceLabel = T "Serial seleccionado no disponible" "Selected serial unavailable"
            $status.ErrorMsg = T "El dispositivo seleccionado ('$($script:SelectedSerial)') no esta listo en ADB." "Selected device ('$($script:SelectedSerial)') is not ready in ADB."
            return [PSCustomObject]$status
        }
    } else {
        if ($readyDevices.Count -eq 0) {
            if ($devices.Count -gt 0) {
                $status.DeviceLabel = T "Pendiente ($($devices[0].State))" "Pending ($($devices[0].State))"
                $status.ErrorMsg = T "Dispositivo detectado en estado '$($devices[0].State)'. Acepta la depuracion USB en la pantalla del telefono." "Device detected in state '$($devices[0].State)'. Accept the USB Debugging prompt on the phone screen."
            } else {
                $status.ErrorMsg = T "No hay ningun dispositivo conectado por ADB." "No ADB device connected."
            }
            return [PSCustomObject]$status
        }
        if ($readyDevices.Count -gt 1) {
            $status.MultiDevices = $true
            $status.DeviceLabel = T "$($readyDevices.Count) dispositivos (usa opcion D)" "$($readyDevices.Count) devices (use option D)"
            $status.ErrorMsg = T "Hay $($readyDevices.Count) dispositivos ADB conectados. Selecciona uno en la opcion D." "$($readyDevices.Count) ADB devices are connected. Pick one with option D."
            return [PSCustomObject]$status
        }
    }

    $adbArgs = Get-AdbArgs
    $model = ((& adb @adbArgs shell "getprop ro.product.model" 2>$null) -join "").Trim()
    if (-not $model) { $model = "Android" }
    $status.DeviceOk = $true
    $activeTag = T "[serial activo]" "[active serial]"
    $status.DeviceLabel = if ($script:SelectedSerial) { "$model $activeTag" } else { $model }

    $rootOut = (& adb @adbArgs shell "su -c id" 2>&1) -join "`n"
    if ($LASTEXITCODE -eq 0 -and $rootOut -match "uid=0\(") {
        $status.RootOk = $true
    } else {
        $status.ErrorMsg = T "No se obtuvo root en 'Shell'. Abre KernelSU Next -> Superusuario y activa root para Shell (UID 2000)." "Could not get root for 'Shell'. Open KernelSU Next -> Superuser and enable root for Shell (UID 2000)."
    }

    return [PSCustomObject]$status
}

function Assert-Ready {
    param([switch]$RequireRoot)
    $st = Get-DeviceStatus
    if (-not $st.AdbOk -or -not $st.DeviceOk) {
        Write-Host ""
        Write-Host "ERROR: $($st.ErrorMsg)" -ForegroundColor Red
        return $false
    }
    if ($RequireRoot -and -not $st.RootOk) {
        Write-Host ""
        Write-Host "ERROR: $($st.ErrorMsg)" -ForegroundColor Red
        return $false
    }
    return $true
}

function Show-Header {
    param([object]$Status)
    try { Clear-Host } catch {}
    Write-Host "+======================================================================+" -ForegroundColor Cyan
    Write-Host "|   HyperOS 4 Global/EEA (OS4.0.2.0 / OS4.0.1.0) + EVONIX 4.6.1        |" -ForegroundColor Cyan
    Write-Host (T "|   Menu Interactivo - POCO X7 Pro (rodin_global / rodin_eea)          |" "|   Interactive Menu - POCO X7 Pro (rodin_global / rodin_eea)          |") -ForegroundColor Cyan
    Write-Host "+======================================================================+" -ForegroundColor Cyan

    Write-Host "  ADB: " -NoNewline -ForegroundColor Gray
    if ($Status.AdbOk) { Write-Host "OK" -NoNewline -ForegroundColor Green } else { Write-Host (T "NO ENCONTRADO" "NOT FOUND") -NoNewline -ForegroundColor Red }

    Write-Host (T "  |  Dispositivo: " "  |  Device: ") -NoNewline -ForegroundColor Gray
    if ($Status.DeviceOk) { Write-Host $Status.DeviceLabel -NoNewline -ForegroundColor Green } else { Write-Host $Status.DeviceLabel -NoNewline -ForegroundColor Yellow }

    Write-Host "  |  Root Shell: " -NoNewline -ForegroundColor Gray
    if ($Status.RootOk) { Write-Host "OK" -ForegroundColor Green } else { Write-Host "NO" -ForegroundColor Red }

    if ($Status.ErrorMsg) {
        Write-Host (T "  Aviso: $($Status.ErrorMsg)" "  Notice: $($Status.ErrorMsg)") -ForegroundColor Yellow
    }
    Write-Host "------------------------------------------------------------------------" -ForegroundColor DarkGray
}

function Invoke-Script01 {
    param(
        [switch]$SkipExtraHos4,
        [switch]$RemoveGetApps,
        [switch]$SkipArtCompile,
        [switch]$OnlyArtCompile,
        [switch]$CompileUserApps,
        [switch]$OnlyFixRustLauncherPoco,
        [switch]$OnlySwitchXiaomiTelephonyGlobal,
        [switch]$OnlyRemoveGetApps,
        [switch]$OnlyEnableAdbUsbSecurity,
        [switch]$OnlyRemoveMiuiInstaller,
        [switch]$OnlyExtraCleanGroup1,
        [switch]$OnlyExtraCleanAntivirus,
        [switch]$OnlyExtraCleanXmsf,
        [switch]$OnlyExtraCleanOptApps,
        [switch]$OnlySetPrivateDns,
        [string]$PrivateDnsHost = "",
        [switch]$OnlyExtraCleanAll,
        [switch]$OnlyRevertExtraClean
    )
    if (-not (Test-Path $script:Script01)) {
        Write-Host (T "ERROR: No se encontro el script: $($script:Script01)" "ERROR: Script not found: $($script:Script01)") -ForegroundColor Red
        return
    }
    if (-not (Assert-Ready -RequireRoot)) { return }

    $params = @{ Lang = $script:CurrentLang }
    if ($script:SelectedSerial)             { $params["Serial"] = $script:SelectedSerial }
    if ($SkipExtraHos4)                     { $params["SkipExtraHos4"] = $true }
    if ($RemoveGetApps)                     { $params["RemoveGetApps"] = $true }
    if ($SkipArtCompile)                    { $params["SkipArtCompile"] = $true }
    if ($OnlyArtCompile)                    { $params["OnlyArtCompile"] = $true }
    if ($CompileUserApps)                   { $params["CompileUserApps"] = $true }
    if ($OnlyFixRustLauncherPoco)           { $params["OnlyFixRustLauncherPoco"] = $true }
    if ($OnlySwitchXiaomiTelephonyGlobal)   { $params["OnlySwitchXiaomiTelephonyGlobal"] = $true }
    if ($OnlyRemoveGetApps)                 { $params["OnlyRemoveGetApps"] = $true }
    if ($OnlyEnableAdbUsbSecurity)          { $params["OnlyEnableAdbUsbSecurity"] = $true }
    if ($OnlyRemoveMiuiInstaller)           { $params["OnlyRemoveMiuiInstaller"] = $true }
    if ($OnlyExtraCleanGroup1)              { $params["OnlyExtraCleanGroup1"] = $true }
    if ($OnlyExtraCleanAntivirus)           { $params["OnlyExtraCleanAntivirus"] = $true }
    if ($OnlyExtraCleanXmsf)                { $params["OnlyExtraCleanXmsf"] = $true }
    if ($OnlyExtraCleanOptApps)             { $params["OnlyExtraCleanOptApps"] = $true }
    if ($OnlySetPrivateDns)                 { $params["OnlySetPrivateDns"] = $true }
    if ($PrivateDnsHost)                    { $params["PrivateDnsHost"] = $PrivateDnsHost }
    if ($OnlyExtraCleanAll)                 { $params["OnlyExtraCleanAll"] = $true }
    if ($OnlyRevertExtraClean)              { $params["OnlyRevertExtraClean"] = $true }

    Write-Host ""
    & $script:Script01 @params
}

function Invoke-Script02 {
    if (-not (Test-Path $script:Script02)) {
        Write-Host (T "ERROR: No se encontro el script: $($script:Script02)" "ERROR: Script not found: $($script:Script02)") -ForegroundColor Red
        return
    }
    if (-not (Assert-Ready -RequireRoot)) { return }

    $params = @{ Lang = $script:CurrentLang }
    if ($script:SelectedSerial) { $params["Serial"] = $script:SelectedSerial }

    Write-Host ""
    & $script:Script02 @params
}

function Show-DeviceDiagnostics {
    if (-not (Assert-Ready -RequireRoot)) { return }
    $adbArgs = Get-AdbArgs
    Write-Host ""
    Write-Host (T "=== Estado actual del dispositivo ===" "=== Current Device Status ===") -ForegroundColor Cyan

    $diagHeader = "su -c '`nDIAG_LANG=$($script:CurrentLang)`n"
    $diagBody = @'
ud_dev=$(basename "$(readlink -f /dev/block/by-name/userdata 2>/dev/null)" 2>/dev/null | sed "s/[0-9]*$//")
[ -d "/sys/block/$ud_dev" ] || ud_dev="sdc"
dns_mode=$(settings get global private_dns_mode 2>/dev/null)
dns_host=$(settings get global private_dns_specifier 2>/dev/null)
ad_aaid=$(settings get global ad_aaid 2>/dev/null)
act_log=$(settings get global activity_starts_logging_enabled 2>/dev/null)
adsvc_kill=$(device_config get adservices global_kill_switch 2>/dev/null)
dc_sync=$(device_config get_sync_disabled_for_tests 2>/dev/null)
ar_guard=$(if [ -f /data/adb/.hos4_disable_arcore ]; then echo ON; else echo OFF; fi)
pkg_st_en() {
  if pm list packages -d | grep -q "^package:${1}$"; then echo DISABLED
  elif pm path "$1" >/dev/null 2>&1; then echo ENABLED
  else echo ABSENT
  fi
}
pkg_st_es() {
  if pm list packages -d | grep -q "^package:${1}$"; then echo DESH
  elif pm path "$1" >/dev/null 2>&1; then echo HAB
  else echo NO
  fi
}
if [ "$DIAG_LANG" = "en" ]; then
  echo "Model        : $(getprop ro.product.model) ($(getprop ro.product.name))"
  echo "ROM          : $(getprop ro.build.version.incremental) (Android $(getprop ro.build.version.release), SDK $(getprop ro.build.version.sdk), patch $(getprop ro.build.version.security_patch))"
  echo "Kernel       : $(uname -r)"
  echo "SELinux      : $(getenforce 2>/dev/null || echo unknown) | VBoot=$(getprop ro.boot.verifiedbootstate) | Lock=$(getprop ro.boot.flash.locked)"
  echo "traced       : persist.traced.enable=$(getprop persist.traced.enable) | service=$(getprop init.svc.traced)"
  echo "misight      : persist.sys.misight.detectswtich=$(getprop persist.sys.misight.detectswtich) | ue_mode=$(getprop persist.sys.misight.ue_mode) | service=$(getprop init.svc.misight)"
  echo "5G Saver     : power_center_5g_save_mode=$(settings get system power_center_5g_save_mode)"
  echo "PAI Guard    : $(if [ -x /data/adb/service.d/block_pai_hos4.sh ]; then echo ACTIVE; else echo NO; fi) | PAI_installed=$(if pm path android.autoinstalls.config.Xiaomi.model >/dev/null 2>&1; then echo YES; else echo NO; fi)"
  echo "Extra Guard  : $(if [ -x /data/adb/service.d/hos4_extra_clean_persist.sh ]; then echo ACTIVE; else echo NO; fi) | connsys_dump=$(getprop persist.vendor.connsys.coredump.mode) | ads=$(settings get global personalized_ad_enabled) | upload_apk=$(settings get global upload_apk_enable)"
  echo "Log Daemons  : bt=$(getprop init.svc.bt_dump) | wifi=$(getprop init.svc.wifi_dump) | emd=$(getprop init.svc.emdlogger) | chg=$(getprop init.svc.charge_logger) | moblog=$(getprop init.svc.mobile_log_d) | mbrain=$(getprop init.svc.vendor.mbrain-default)"
  echo "Privacy/Ads  : ad_aaid=${ad_aaid} | act_log=${act_log} | adsvc_kill=${adsvc_kill} | dc_sync=${dc_sync}"
  echo "Extra Pkgs   : mis=$(if pm path com.xiaomi.mis >/dev/null 2>&1; then echo INSTALLED; else echo REMOVED; fi) | guard=$(pkg_st_en com.miui.guardprovider) | keeper=$(if ! pm path com.xiaomi.xmsfkeeper >/dev/null 2>&1; then echo REMOVED; elif pm list packages -d | grep -q "^package:com.xiaomi.xmsfkeeper$"; then echo DISABLED; else echo ENABLED; fi) | xmsf=$(pkg_st_en com.xiaomi.xmsf)"
  echo "Opt Apps 2C  : suw=$(pkg_st_en com.google.android.setupwizard) | vsim=$(pkg_st_en com.miui.vsimcore) | hc=$(pkg_st_en com.google.android.healthconnect.controller) | tts=$(pkg_st_en com.google.android.tts) | arcore=$(pkg_st_en com.google.ar.core) | ar_guard=${ar_guard}"
  echo "I/O & Net    : io(${ud_dev})=$(cat /sys/block/${ud_dev}/queue/scheduler 2>/dev/null) | boot(sda)=$(cat /sys/block/sda/queue/scheduler 2>/dev/null) | tcp=$(cat /proc/sys/net/ipv4/tcp_congestion_control 2>/dev/null)"
  echo "ExtRAM(extm) : persist.miui.extm.enable=$(getprop persist.miui.extm.enable)"
  echo "USB/ADB Sec  : adbinstall=$(getprop persist.security.adbinstall) | adbinput=$(getprop persist.security.adbinput) | sec_install=$(settings get secure security_adb_install_enable 2>/dev/null)"
  echo "Private DNS  : ${dns_mode} (${dns_host})"
  echo "HOME Role    : $(cmd role get-role-holders --user 0 android.app.role.HOME 2>/dev/null) (prop=$(getprop ro.miui.product.home))"
  echo "BROWSER Role : $(cmd role get-role-holders --user 0 android.app.role.BROWSER 2>/dev/null)"
  echo "DIALER Role  : $(cmd role get-role-holders --user 0 android.app.role.DIALER 2>/dev/null)"
  echo "SMS Role     : $(cmd role get-role-holders --user 0 android.app.role.SMS 2>/dev/null)"
  echo "MTK Services :"
  for p in com.mediatek.voicecommand com.mediatek.voiceunlock; do
    if pm list packages -d | grep -q "^package:${p}$"; then
      echo "  - $p : DISABLED"
    elif pm path "$p" >/dev/null 2>&1; then
      echo "  - $p : ENABLED"
    else
      echo "  - $p : NOT PRESENT"
    fi
  done
  user_cnt=$(pm list packages -3 2>/dev/null | wc -l | tr -d " ")
  sys_cnt=$(pm list packages -s 2>/dev/null | wc -l | tr -d " ")
  echo "Packages     : $user_cnt in /data (-3) | $sys_cnt system (-s)"
  if [ -d /data/adb/modules ]; then
    mod_total=0; mod_on=0
    for d in /data/adb/modules/*; do
      [ -d "$d" ] || continue
      mod_total=$((mod_total+1))
      if [ ! -f "$d/disable" ] && [ ! -f "$d/remove" ]; then mod_on=$((mod_on+1)); fi
    done
    echo "KSU Modules  : $mod_on active out of $mod_total installed"
  fi
else
  echo "Modelo       : $(getprop ro.product.model) ($(getprop ro.product.name))"
  echo "ROM          : $(getprop ro.build.version.incremental) (Android $(getprop ro.build.version.release), SDK $(getprop ro.build.version.sdk), parche $(getprop ro.build.version.security_patch))"
  echo "Kernel       : $(uname -r)"
  echo "SELinux      : $(getenforce 2>/dev/null || echo desconocido) | VBoot=$(getprop ro.boot.verifiedbootstate) | Lock=$(getprop ro.boot.flash.locked)"
  echo "traced       : persist.traced.enable=$(getprop persist.traced.enable) | servicio=$(getprop init.svc.traced)"
  echo "misight      : persist.sys.misight.detectswtich=$(getprop persist.sys.misight.detectswtich) | ue_mode=$(getprop persist.sys.misight.ue_mode) | servicio=$(getprop init.svc.misight)"
  echo "Ahorro 5G    : power_center_5g_save_mode=$(settings get system power_center_5g_save_mode)"
  echo "Bloqueo PAI  : $(if [ -x /data/adb/service.d/block_pai_hos4.sh ]; then echo ACTIVO; else echo NO; fi) | PAI_installed=$(if pm path android.autoinstalls.config.Xiaomi.model >/dev/null 2>&1; then echo SI; else echo NO; fi)"
  echo "Guard Extra  : $(if [ -x /data/adb/service.d/hos4_extra_clean_persist.sh ]; then echo ACTIVO; else echo NO; fi) | connsys_dump=$(getprop persist.vendor.connsys.coredump.mode) | ads=$(settings get global personalized_ad_enabled) | upload_apk=$(settings get global upload_apk_enable)"
  echo "Daemons Logs : bt=$(getprop init.svc.bt_dump) | wifi=$(getprop init.svc.wifi_dump) | emd=$(getprop init.svc.emdlogger) | chg=$(getprop init.svc.charge_logger) | moblog=$(getprop init.svc.mobile_log_d) | mbrain=$(getprop init.svc.vendor.mbrain-default)"
  echo "Privacidad   : ad_aaid=${ad_aaid} | act_log=${act_log} | adsvc_kill=${adsvc_kill} | dc_sync=${dc_sync}"
  echo "Paq. Extra   : mis=$(if pm path com.xiaomi.mis >/dev/null 2>&1; then echo INSTALADO; else echo ELIMINADO; fi) | guard=$(pkg_st_es com.miui.guardprovider) | keeper=$(if ! pm path com.xiaomi.xmsfkeeper >/dev/null 2>&1; then echo ELIMINADO; elif pm list packages -d | grep -q "^package:com.xiaomi.xmsfkeeper$"; then echo DESH; else echo HAB; fi) | xmsf=$(pkg_st_es com.xiaomi.xmsf)"
  echo "Apps Opc 2C  : suw=$(pkg_st_es com.google.android.setupwizard) | vsim=$(pkg_st_es com.miui.vsimcore) | hc=$(pkg_st_es com.google.android.healthconnect.controller) | tts=$(pkg_st_es com.google.android.tts) | arcore=$(pkg_st_es com.google.ar.core) | ar_guard=${ar_guard}"
  echo "I/O y Red    : io(${ud_dev})=$(cat /sys/block/${ud_dev}/queue/scheduler 2>/dev/null) | boot(sda)=$(cat /sys/block/sda/queue/scheduler 2>/dev/null) | tcp=$(cat /proc/sys/net/ipv4/tcp_congestion_control 2>/dev/null)"
  echo "ExtRAM(extm) : persist.miui.extm.enable=$(getprop persist.miui.extm.enable)"
  echo "USB/ADB Sec  : adbinstall=$(getprop persist.security.adbinstall) | adbinput=$(getprop persist.security.adbinput) | sec_install=$(settings get secure security_adb_install_enable 2>/dev/null)"
  echo "DNS Privado  : ${dns_mode} (${dns_host})"
  echo "Rol HOME     : $(cmd role get-role-holders --user 0 android.app.role.HOME 2>/dev/null) (prop=$(getprop ro.miui.product.home))"
  echo "Rol BROWSER  : $(cmd role get-role-holders --user 0 android.app.role.BROWSER 2>/dev/null)"
  echo "Rol DIALER   : $(cmd role get-role-holders --user 0 android.app.role.DIALER 2>/dev/null)"
  echo "Rol SMS      : $(cmd role get-role-holders --user 0 android.app.role.SMS 2>/dev/null)"
  echo "Servicios MTK:"
  for p in com.mediatek.voicecommand com.mediatek.voiceunlock; do
    if pm list packages -d | grep -q "^package:${p}$"; then
      echo "  - $p : DESHABILITADO"
    elif pm path "$p" >/dev/null 2>&1; then
      echo "  - $p : HABILITADO"
    else
      echo "  - $p : NO PRESENTE"
    fi
  done
  user_cnt=$(pm list packages -3 2>/dev/null | wc -l | tr -d " ")
  sys_cnt=$(pm list packages -s 2>/dev/null | wc -l | tr -d " ")
  echo "Paquetes     : $user_cnt en /data (-3) | $sys_cnt en sistema (-s)"
  if [ -d /data/adb/modules ]; then
    mod_total=0; mod_on=0
    for d in /data/adb/modules/*; do
      [ -d "$d" ] || continue
      mod_total=$((mod_total+1))
      if [ ! -f "$d/disable" ] && [ ! -f "$d/remove" ]; then mod_on=$((mod_on+1)); fi
    done
    echo "Modulos KSU  : $mod_on activos de $mod_total instalados"
  fi
fi
'@
    $diagScript = $diagHeader + $diagBody + "`n'`n"
    $diagScript -replace "`r", "" | & adb @adbArgs shell sh
}

function Show-ExtraCleanDescription {
    $st = Get-DeviceStatus
    Show-Header -Status $st
    Write-Host ""
    Write-Host (T " === DESCRIPCION DETALLADA: LIMPIEZA EXTRA AVANZADA (0 BUCLES) ===" " === DETAILED DESCRIPTION: ADVANCED EXTRA CLEAN (0 RETRY LOOPS) ===") -ForegroundColor Cyan
    Write-Host ""
    Write-Host (T " [GRUPO 1] 100% seguro, 0 drenaje (RECOMENDADO):" " [GROUP 1] 100% safe, 0 drain (RECOMMENDED):") -ForegroundColor Green
    Write-Host (T "  - Flags de sistema: personalized_ad_enabled=0, upload_apk_enable=0," "  - System flags: personalized_ad_enabled=0, upload_apk_enable=0,")
    Write-Host (T "    delete global.ad_aaid y activity_starts_logging_enabled=0." "    delete global.ad_aaid and activity_starts_logging_enabled=0.") -ForegroundColor DarkGray
    Write-Host (T "  - com.xiaomi.mis: servicio residual de Continuity/AICR con ChargerReceiver." "  - com.xiaomi.mis: leftover Continuity/AICR service with ChargerReceiver.")
    Write-Host (T "  - 6 daemons de logs/analitica: persist.vendor.connsys.coredump.mode=0," "  - 6 log/analytics daemons: persist.vendor.connsys.coredump.mode=0,")
    Write-Host (T "    vendor.mtklog.enabled.mobile_log_d=0 + stop bt_dump, wifi_dump," "    vendor.mtklog.enabled.mobile_log_d=0 + stop bt_dump, wifi_dump,") -ForegroundColor DarkGray
    Write-Host (T "    emdlogger, charge_logger, mobile_log_d y vendor.mbrain-default." "    emdlogger, charge_logger, mobile_log_d and vendor.mbrain-default.") -ForegroundColor DarkGray
    Write-Host (T "  - 8 kill switches Google AdServices (Privacy Sandbox) con" "  - 8 Google AdServices (Privacy Sandbox) kill switches with")
    Write-Host (T "    device_config set_sync_disabled_for_tests persistent." "    device_config set_sync_disabled_for_tests persistent.") -ForegroundColor DarkGray
    Write-Host (T "  - 7 providers de ads/analitica/cloud backup en SecurityCenter:" "  - 7 ad/analytics/cloud-backup providers inside SecurityCenter:")
    Write-Host (T "    Facebook Ads, Yandex Ads, AppMetrica, Xiaomi Ad SDK, SystemAd," "    Facebook Ads, Yandex Ads, AppMetrica, Xiaomi Ad SDK, SystemAd,") -ForegroundColor DarkGray
    Write-Host (T "    MonthReport y SettingsCloudBackupService. (Cero UI tocada)." "    MonthReport and SettingsCloudBackupService. (Zero UI touched).") -ForegroundColor DarkGray
    Write-Host ""
    Write-Host (T " [GRUPO 2A] Pareja Antivirus Xiaomi (apagados en conjunto = 0 bucles):" " [GROUP 2A] Xiaomi Antivirus Pair (disabled together = 0 retry loops):") -ForegroundColor Yellow
    Write-Host (T "  - Desactiva 5 componentes: GuardService, DialogService, UpdaterReceiver," "  - Disables 5 components: GuardService, DialogService, UpdaterReceiver,")
    Write-Host (T "    VirusAutoUpdateJobService y VirusScanJobService (cancela jobs 99/210620)" "    VirusAutoUpdateJobService & VirusScanJobService (cancels jobs 99/210620)") -ForegroundColor DarkGray
    Write-Host (T "    PRIMERO, y luego deshabilita com.miui.guardprovider + upload_apk_enable=0." "    FIRST, then disables com.miui.guardprovider + upload_apk_enable=0.") -ForegroundColor DarkGray
    Write-Host (T "  - Pierdes: escaneo antivirus al instalar APKs. Conservas: permisos, bateria," "  - You lose: APK antivirus scanning. You keep: permissions, battery,") -ForegroundColor DarkGray
    Write-Host (T "    Game Turbo, Barra lateral e Hyper Island." "    Game Turbo, Sidebar & Hyper Island.") -ForegroundColor DarkGray
    Write-Host ""
    Write-Host (T " [GRUPO 2B] Pareja Mi Push (orden estricto anti-drenaje):" " [GROUP 2B] Mi Push Pair (strict anti-drain order):") -ForegroundColor Yellow
    Write-Host (T "  - Desinstala (user 0) PRIMERO com.xiaomi.xmsfkeeper (libera el proceso" "  - Uninstalls (user 0) com.xiaomi.xmsfkeeper FIRST (frees the ~134 MB")
    Write-Host (T "    PERSISTENT de ~134 MB); luego deshabilita com.xiaomi.xmsf + receivers." "    PERSISTENT process); then disables com.xiaomi.xmsf + push receivers.") -ForegroundColor DarkGray
    Write-Host (T "    100% reversible via install-existing en E -> 8." "    100% reversible via install-existing in E -> 8.") -ForegroundColor DarkGray
    Write-Host (T "  - Pierdes: notificaciones Mi Push de apps Xiaomi. Conservas: WhatsApp," "  - You lose: Xiaomi Mi Push notifications. You keep: WhatsApp,") -ForegroundColor DarkGray
    Write-Host (T "    Telegram, Gmail y todas las apps Google (usan Google FCM)." "    Telegram, Gmail & all Google/Play Store apps (Google FCM).") -ForegroundColor DarkGray
    Write-Host ""
    Write-Host (T " [GRUPO 2C] 6 apps opcionales + bloqueo persistente ARCore:" " [GROUP 2C] 6 optional apps + persistent ARCore anti-reinstall guard:") -ForegroundColor Yellow
    Write-Host (T "  - Deshabilita (pm disable-user --user 0): setupwizard, vsimcore," "  - Disables (pm disable-user --user 0): setupwizard, vsimcore,")
    Write-Host (T "    healthconnect.controller, health.connect.backuprestore, tts y ar.core." "    healthconnect.controller, health.connect.backuprestore, tts & ar.core.") -ForegroundColor DarkGray
    Write-Host (T "  - ARCore (com.google.ar.core) se limpia (pm clear) y se DESHABILITA" "  - ARCore (com.google.ar.core) is cleared (pm clear) and DISABLED") -ForegroundColor DarkGray
    Write-Host (T "    (NO desinstalado) para que Play Store no lo reinstale automaticamente;" "    (NOT uninstalled) so Play Store will not auto-reinstall it;") -ForegroundColor DarkGray
    Write-Host (T "    protegido por marcador /data/adb/.hos4_disable_arcore en cada arranque." "    guarded by /data/adb/.hos4_disable_arcore marker on every boot.") -ForegroundColor DarkGray
    Write-Host (T "  - Google App (googlequicksearchbox) y Gemini (bard) NO se tocan." "  - Google App (googlequicksearchbox) and Gemini (bard) stay untouched.") -ForegroundColor DarkGray
    Write-Host ""
    Write-Host (T " [DNS PRIVADO] Bloqueador DoT a nivel sistema (0% drenaje):" " [PRIVATE DNS] System-wide DoT ad/tracker blocker (0% battery drain):") -ForegroundColor Cyan
    Write-Host (T "  - Opcion E -> 6 configura dns.adguard-dns.com, dominio personalizado" "  - Option E -> 6 configures dns.adguard-dns.com, a custom DoT host,") -ForegroundColor DarkGray
    Write-Host (T "    o restaura el modo automatico stock (opportunistic)." "    or restores stock automatic mode (opportunistic).") -ForegroundColor DarkGray
    Write-Host ""
    Write-Host (T " [2 AJUSTES MANUALES EN TU CUENTA GOOGLE]:" " [2 MANUAL GOOGLE ACCOUNT TOGGLES]:") -ForegroundColor Cyan
    Write-Host (T "  - Ajustes -> Google -> Todos los servicios -> Uso y diagnostico (apagar)." "  - Settings -> Google -> All services -> Usage & diagnostics (turn OFF).") -ForegroundColor DarkGray
    Write-Host (T "  - Ajustes -> Google -> Todos los servicios -> Anuncios -> Eliminar ID." "  - Settings -> Google -> All services -> Ads -> Delete advertising ID.") -ForegroundColor DarkGray
    Write-Host ""
    Write-Host (T " [PERSISTENCIA EN REINICIOS]:" " [REBOOT PERSISTENCE]:") -ForegroundColor Cyan
    Write-Host (T "  - Paquetes y sub-componentes son NATIVAMENTE persistentes en Android." "  - Packages & sub-components are NATIVELY persistent across reboots.") -ForegroundColor DarkGray
    Write-Host (T "  - Daemons, flags, AdServices y guardia ARCore se mantienen via" "  - Daemons, flags, AdServices & ARCore guard are enforced via") -ForegroundColor DarkGray
    Write-Host (T "    /data/adb/service.d/hos4_extra_clean_persist.sh (0 montajes, SUSFS-safe)." "    /data/adb/service.d/hos4_extra_clean_persist.sh (0 mounts, SUSFS-safe).") -ForegroundColor DarkGray
    Write-Host ""
    Write-Host (T " [NO SE TOCAN INTENCIONALMENTE (evita drenaje/errores)]:" " [INTENTIONALLY UNTOUCHED (avoids drain/errors)]:") -ForegroundColor Magenta
    Write-Host (T "  - lbs_dbg_ext (GPS), netdiag, miteelog (TEE), getdump_hal, aee_aed*," "  - lbs_dbg_ext (GPS), netdiag, miteelog (TEE), getdump_hal, aee_aed*,") -ForegroundColor DarkGray
    Write-Host (T "    com.xiaomi.ugd, com.miui.powerinsight, com.xiaomi.joyose," "    com.xiaomi.ugd, com.miui.powerinsight, com.xiaomi.joyose,") -ForegroundColor DarkGray
    Write-Host (T "    com.xiaomi.account, com.xiaomi.finddevice (bootloop), BeautyService," "    com.xiaomi.account, com.xiaomi.finddevice (bootloop), BeautyService,") -ForegroundColor DarkGray
    Write-Host (T "    Google App y Gemini." "    Google App and Gemini.") -ForegroundColor DarkGray
    Write-Host ""
    Write-Host (T " [DESHACER]: Opcion E -> 8 restaura TODO en orden inverso seguro." " [UNDO]: Option E -> 8 restores EVERYTHING in safe reverse order.") -ForegroundColor Green
    Write-Host "------------------------------------------------------------------------" -ForegroundColor DarkGray
}

function Show-ExtraCleanSubmenu {
    while ($true) {
        $st = Get-DeviceStatus
        Show-Header -Status $st
        Write-Host ""
        Write-Host (T " [SUBMENU: LIMPIEZA EXTRA AVANZADA - GRUPOS 1, 2A, 2B, 2C Y DNS]" " [SUBMENU: ADVANCED EXTRA CLEAN - GROUPS 1, 2A, 2B, 2C & DNS]") -ForegroundColor Yellow
        Write-Host (T "  1) Ver descripcion detallada (que hace, persistencia y 2 ajustes Google)" "  1) View detailed description (what it does, persistence & 2 Google toggles)")
        Write-Host (T "  2) Aplicar Grupo 1 (Ads/APK/AAID, AdServices, MIS, 6 daemons, 7 providers)" "  2) Apply Group 1 (Ads/APK/AAID, AdServices, MIS, 6 daemons, 7 providers)")
        Write-Host (T "  3) Aplicar Grupo 2A - Pareja Antivirus (GuardService + GuardProvider)" "  3) Apply Group 2A - Antivirus Pair (GuardService + GuardProvider)")
        Write-Host (T "  4) Aplicar Grupo 2B - Pareja Mi Push (XMSFKeeper -> XMSF; FCM intacto)" "  4) Apply Group 2B - Mi Push Pair (XMSFKeeper -> XMSF; FCM intact)")
        Write-Host (T "  5) Aplicar Grupo 2C - 6 apps opcionales + guardia ARCore (Google/Gemini OK)" "  5) Apply Group 2C - 6 optional apps + ARCore guard (Google/Gemini untouched)")
        Write-Host (T "  6) Configurar DNS Privado DoT (AdGuard / personalizado / restaurar stock)" "  6) Configure Private DNS DoT (AdGuard / custom / restore stock)")
        Write-Host (T "  7) Aplicar TODO (Grupo 1 + 2A + 2B + 2C; pregunta por AdGuard DNS)" "  7) Apply ALL (Group 1 + 2A + 2B + 2C; prompts for AdGuard DNS)")
        Write-Host (T "  8) Deshacer / Revertir TODA la limpieza extra (orden inverso seguro)" "  8) Undo / Revert ALL extra clean changes (safe reverse order)")
        Write-Host (T "  0) Volver al menu principal" "  0) Return to main menu")
        Write-Host ""
        Write-Host "------------------------------------------------------------------------" -ForegroundColor DarkGray
        $sub = Read-MenuInput (T "Selecciona una opcion" "Select an option")
        if ($null -eq $sub) { return }

        $subReturnMsg = T "Presiona ENTER para volver al submenu de limpieza extra" "Press ENTER to return to the extra clean submenu"
        $cancelSubMsg = T "Operacion cancelada." "Operation cancelled."

        switch ($sub) {
            "1" {
                Show-ExtraCleanDescription
                Pause-Return $subReturnMsg
            }
            "2" {
                Write-Host ""
                if (Confirm-Action (T "Aplicar Grupo 1 (6 daemons, AdServices y persistencia)? (S/N)" "Apply Group 1 (6 daemons, AdServices & persistence)? (Y/N)")) {
                    Invoke-Script01 -OnlyExtraCleanGroup1
                } else {
                    Write-Host $cancelSubMsg -ForegroundColor Gray
                }
                Pause-Return $subReturnMsg
            }
            "3" {
                Write-Host ""
                if (Confirm-Action (T "Desactivar Pareja Antivirus (GuardService + GuardProvider)? (S/N)" "Disable Antivirus Pair (GuardService + GuardProvider)? (Y/N)")) {
                    Invoke-Script01 -OnlyExtraCleanAntivirus
                } else {
                    Write-Host $cancelSubMsg -ForegroundColor Gray
                }
                Pause-Return $subReturnMsg
            }
            "4" {
                Write-Host ""
                if (Confirm-Action (T "Desactivar Pareja Mi Push (XMSFKeeper -> XMSF; FCM intacto)? (S/N)" "Disable Mi Push Pair (XMSFKeeper -> XMSF; FCM intact)? (Y/N)")) {
                    Invoke-Script01 -OnlyExtraCleanXmsf
                } else {
                    Write-Host $cancelSubMsg -ForegroundColor Gray
                }
                Pause-Return $subReturnMsg
            }
            "5" {
                Write-Host ""
                if (Confirm-Action (T "Deshabilitar las 6 apps opcionales de Grupo 2C + guardia ARCore? (S/N)" "Disable the 6 optional Group 2C apps + ARCore guard? (Y/N)")) {
                    Invoke-Script01 -OnlyExtraCleanOptApps
                } else {
                    Write-Host $cancelSubMsg -ForegroundColor Gray
                }
                Pause-Return $subReturnMsg
            }
            "6" {
                Write-Host ""
                Write-Host (T " [DNS PRIVADO DoT]:" " [PRIVATE DNS DoT]:") -ForegroundColor Cyan
                Write-Host (T "  1) AdGuard DNS (dns.adguard-dns.com) [Recomendado]" "  1) AdGuard DNS (dns.adguard-dns.com) [Recommended]")
                Write-Host (T "  2) Hostname DoT personalizado (ej. NextDNS / uBlockDNS)" "  2) Custom DoT hostname (e.g. NextDNS / uBlockDNS)")
                Write-Host (T "  3) Restaurar modo automatico stock (opportunistic)" "  3) Restore stock automatic mode (opportunistic)")
                Write-Host (T "  0) Cancelar" "  0) Cancel")
                Write-Host ""
                $dnsPick = Read-MenuInput (T "Elige una opcion" "Choose an option")
                switch ($dnsPick) {
                    "1" {
                        Invoke-Script01 -OnlySetPrivateDns -PrivateDnsHost "dns.adguard-dns.com"
                    }
                    "2" {
                        $customHost = Read-MenuInput (T "Ingresa el hostname DoT (ENTER para cancelar)" "Enter the DoT hostname (ENTER to cancel)")
                        if ($customHost) {
                            Invoke-Script01 -OnlySetPrivateDns -PrivateDnsHost $customHost
                        } else {
                            Write-Host $cancelSubMsg -ForegroundColor Gray
                        }
                    }
                    "3" {
                        Invoke-Script01 -OnlySetPrivateDns -PrivateDnsHost "opportunistic"
                    }
                    default {
                        Write-Host $cancelSubMsg -ForegroundColor Gray
                    }
                }
                Pause-Return $subReturnMsg
            }
            "7" {
                Write-Host ""
                if (Confirm-Action (T "Aplicar TODO (Grupo 1 + 2A + 2B + 2C, persistente y reversible)? (S/N)" "Apply ALL (Group 1 + 2A + 2B + 2C, persistent & reversible)? (Y/N)")) {
                    Invoke-Script01 -OnlyExtraCleanAll
                    Write-Host ""
                    if (Confirm-Action (T "Deseas activar tambien DNS Privado AdGuard (dns.adguard-dns.com)? (S/N)" "Do you also want to enable AdGuard Private DNS (dns.adguard-dns.com)? (Y/N)")) {
                        Invoke-Script01 -OnlySetPrivateDns -PrivateDnsHost "dns.adguard-dns.com"
                    }
                } else {
                    Write-Host $cancelSubMsg -ForegroundColor Gray
                }
                Pause-Return $subReturnMsg
            }
            "8" {
                Write-Host ""
                if (Confirm-Action (T "Revertir TODA la limpieza extra y quitar el guardian de service.d? (S/N)" "Revert ALL extra clean changes and remove the service.d guard? (Y/N)")) {
                    Invoke-Script01 -OnlyRevertExtraClean
                } else {
                    Write-Host $cancelSubMsg -ForegroundColor Gray
                }
                Pause-Return $subReturnMsg
            }
            "0" { return }
            default {
                Write-Host (T "Opcion no valida." "Invalid option.") -ForegroundColor Yellow
                Start-Sleep -Milliseconds 900
            }
        }
    }
}

function Show-RestoreSubmenu {
    while ($true) {
        $st = Get-DeviceStatus
        Show-Header -Status $st
        Write-Host ""
        Write-Host (T " [SUBMENU: RESTAURAR APPS, SERVICIOS MTK Y ART]" " [SUBMENU: RESTORE APPS, MTK SERVICES & ART]") -ForegroundColor Yellow
        Write-Host (T "  1) Restaurar app de sistema (cmd package install-existing <paquete>)" "  1) Restore system app (cmd package install-existing <package>)")
        Write-Host (T "  2) Restaurar app de /product/data-app/ (lista numerada automatica)" "  2) Restore /product/data-app/ app (automatic numbered list)")
        Write-Host (T "  3) Rehabilitar los 2 servicios MediaTek de voz (voicecommand, voiceunlock)" "  3) Re-enable the 2 MediaTek voice services (voicecommand, voiceunlock)")
        Write-Host (T "  4) Restablecer compilacion ART de una app (compile --reset)" "  4) Reset ART compilation for an app (compile --reset)")
        Write-Host (T "  0) Volver al menu principal" "  0) Return to main menu")
        Write-Host ""
        Write-Host "------------------------------------------------------------------------" -ForegroundColor DarkGray
        $sub = Read-MenuInput (T "Selecciona una opcion" "Select an option")
        if ($null -eq $sub) { return }

        $subReturnMsg = T "Presiona ENTER para volver al submenu de restauracion" "Press ENTER to return to the restore submenu"

        switch ($sub) {
            "1" {
                $ran = $false
                if (Assert-Ready) {
                    Write-Host ""
                    Write-Host (T "Ejemplos: com.xiaomi.aicr | com.android.chrome | com.google.android.dialer" "Examples: com.xiaomi.aicr | com.android.chrome | com.google.android.dialer") -ForegroundColor Gray
                    $pkg = Read-MenuInput (T "Ingresa el nombre exacto del paquete (ENTER para cancelar)" "Enter the exact package name (ENTER to cancel)")
                    if ($pkg) {
                        $ran = $true
                        if ($pkg -notmatch '^[A-Za-z0-9_.]+$') {
                            Write-Host (T "Nombre de paquete invalido." "Invalid package name.") -ForegroundColor Red
                        } else {
                            $adbArgs = Get-AdbArgs
                            Write-Host (T "Restaurando $pkg ..." "Restoring $pkg ...") -ForegroundColor Cyan
                            & adb @adbArgs shell cmd package install-existing $pkg
                        }
                    }
                } else {
                    $ran = $true
                }
                if ($ran) { Pause-Return $subReturnMsg }
            }
            "2" {
                $ran = $false
                if (Assert-Ready -RequireRoot) {
                    $adbArgs = Get-AdbArgs
                    Write-Host ""
                    Write-Host (T "Consultando /product/data-app/ en el dispositivo..." "Listing /product/data-app/ on the device...") -ForegroundColor Cyan
                    $rawFolders = & adb @adbArgs shell "su -c 'ls -1 /product/data-app/'" 2>&1
                    $folders = @($rawFolders | ForEach-Object { $_.ToString().Trim() } | Where-Object { $_ -match '^[A-Za-z0-9_.\-]+$' } | Sort-Object)

                    if ($folders.Count -eq 0) {
                        Write-Host (T "No se encontraron carpetas en /product/data-app/." "No folders found in /product/data-app/.") -ForegroundColor Yellow
                        $ran = $true
                    } else {
                        Write-Host ""
                        Write-Host (T "APKs originales disponibles en la ROM:" "Original ROM APKs available:") -ForegroundColor Green
                        for ($i = 0; $i -lt $folders.Count; $i++) {
                            Write-Host ("  {0,2}) {1}" -f ($i + 1), $folders[$i])
                        }
                        Write-Host (T "   0) Cancelar" "   0) Cancel")
                        Write-Host ""
                        $pick = Read-MenuInput (T "Elige el numero de la app a restaurar" "Enter the number of the app to restore")
                        $idx = 0
                        if ($pick -and [int]::TryParse($pick, [ref]$idx) -and $idx -ge 1 -and $idx -le $folders.Count) {
                            $ran = $true
                            $folder = $folders[$idx - 1]
                            $rawApks = & adb @adbArgs shell "su -c 'ls -1 /product/data-app/$folder/'" 2>&1
                            $apk = @($rawApks | ForEach-Object { $_.ToString().Trim() } | Where-Object { $_ -match '^[A-Za-z0-9_.\-]+\.apk$' }) | Select-Object -First 1
                            if (-not $apk) {
                                Write-Host (T "No se encontro ningun archivo .apk dentro de /product/data-app/$folder/." "No .apk file found inside /product/data-app/$folder/.") -ForegroundColor Red
                            } else {
                                Write-Host (T "Instalando $folder/$apk ..." "Installing $folder/$apk ...") -ForegroundColor Cyan
                                $installCmd = "su -c 'cp /product/data-app/$folder/$apk /data/local/tmp/restore_app.apk && chmod 644 /data/local/tmp/restore_app.apk && (pm install /data/local/tmp/restore_app.apk; rc=`$?; rm -f /data/local/tmp/restore_app.apk; exit `$rc)'"
                                $installOut = & adb @adbArgs shell $installCmd 2>&1
                                $installRc = $LASTEXITCODE
                                $installOut | ForEach-Object { Write-Host $_ }
                                if ($installRc -eq 0 -and (($installOut -join "`n") -match "Success")) {
                                    Write-Host (T "App restaurada correctamente." "App restored successfully.") -ForegroundColor Green
                                } else {
                                    Write-Host (T "No se pudo completar la instalacion (codigo $installRc)." "Installation could not be completed (code $installRc).") -ForegroundColor Red
                                }
                            }
                        } elseif ($pick -and $pick -ne "0") {
                            $ran = $true
                            Write-Host (T "Seleccion fuera de rango." "Selection out of range.") -ForegroundColor Yellow
                        }
                    }
                } else {
                    $ran = $true
                }
                if ($ran) { Pause-Return $subReturnMsg }
            }
            "3" {
                if (Assert-Ready -RequireRoot) {
                    $adbArgs = Get-AdbArgs
                    Write-Host ""
                    Write-Host (T "Rehabilitando servicios MediaTek de voz..." "Re-enabling MediaTek voice services...") -ForegroundColor Cyan
                    & adb @adbArgs shell "su -c 'pm enable com.mediatek.voicecommand && pm enable com.mediatek.voiceunlock'"
                }
                Pause-Return $subReturnMsg
            }
            "4" {
                $ran = $false
                if (Assert-Ready -RequireRoot) {
                    Write-Host ""
                    $pkg = Read-MenuInput (T "Ingresa el nombre exacto del paquete para restablecer ART (ENTER para cancelar)" "Enter the exact package name to reset ART (ENTER to cancel)")
                    if ($pkg) {
                        $ran = $true
                        if ($pkg -notmatch '^[A-Za-z0-9_.]+$') {
                            Write-Host (T "Nombre de paquete invalido." "Invalid package name.") -ForegroundColor Red
                        } else {
                            $adbArgs = Get-AdbArgs
                            Write-Host (T "Restableciendo perfil ART de $pkg ..." "Resetting ART profile for $pkg ...") -ForegroundColor Cyan
                            & adb @adbArgs shell "su -c 'cmd package compile --reset $pkg'"
                        }
                    }
                } else {
                    $ran = $true
                }
                if ($ran) { Pause-Return $subReturnMsg }
            }
            "0" { return }
            default {
                Write-Host (T "Opcion no valida." "Invalid option.") -ForegroundColor Yellow
                Start-Sleep -Milliseconds 900
            }
        }
    }
}

function Select-AdbDevice {
    Write-Host ""
    if (-not (Get-Command adb -ErrorAction SilentlyContinue)) {
        Write-Host (T "ERROR: No se encontro 'adb' en el PATH." "ERROR: 'adb' was not found in PATH.") -ForegroundColor Red
        return
    }
    $devices = @(Get-ConnectedDevices)
    if ($devices.Count -eq 0) {
        Write-Host (T "No hay dispositivos conectados en 'adb devices'." "No connected devices found in 'adb devices'.") -ForegroundColor Yellow
        $script:SelectedSerial = ""
        return
    }

    Write-Host (T "Dispositivos ADB detectados:" "Detected ADB devices:") -ForegroundColor Cyan
    for ($i = 0; $i -lt $devices.Count; $i++) {
        $curTag = T " [ACTUAL]" " [CURRENT]"
        $mark = if ($script:SelectedSerial -eq $devices[$i].Serial) { $curTag } else { "" }
        Write-Host ("  {0}) {1} ({2}) {3}{4}" -f ($i + 1), $devices[$i].Serial, $devices[$i].State, $devices[$i].Info, $mark)
    }
    Write-Host (T "  A) Automatico (sin fijar serial)" "  A) Automatic (do not pin serial)")
    Write-Host (T "  0) Cancelar" "  0) Cancel")
    Write-Host ""
    $pick = Read-MenuInput (T "Selecciona una opcion" "Select an option")
    if ($null -eq $pick) { return }
    if ($pick -match '^[Aa]$') {
        $script:SelectedSerial = ""
        Write-Host (T "Modo automatico activado." "Automatic mode enabled.") -ForegroundColor Green
        return
    }
    $idx = 0
    if ([int]::TryParse($pick, [ref]$idx) -and $idx -ge 1 -and $idx -le $devices.Count) {
        $script:SelectedSerial = $devices[$idx - 1].Serial
        Write-Host (T "Dispositivo seleccionado: $($script:SelectedSerial)" "Selected device: $($script:SelectedSerial)") -ForegroundColor Green
    }
}

while ($true) {
    $status = Get-DeviceStatus
    Show-Header -Status $status

    Write-Host ""
    Write-Host (T " [PASO 1: LIMPIEZA INICIAL - HYPEROS 4 GLOBAL / EEA]" " [STEP 1: INITIAL DEBLOAT - HYPEROS 4 GLOBAL / EEA]") -ForegroundColor Yellow
    Write-Host (T "  1) Limpieza completa (129 apps + GetApps opcional) + Ajustes SIN ART" "  1) Full debloat (129 apps + optional GetApps) + Tweaks WITHOUT ART")
    Write-Host (T "     (Recomendado primero, antes de instalar modulos KSU y tus apps)" "     (Recommended first, before installing KSU modules and your apps)") -ForegroundColor DarkGray
    Write-Host (T "  2) Limpieza completa (129 apps + GetApps opcional) + Ajustes + ART core" "  2) Full debloat (129 apps + optional GetApps) + Tweaks + Core ART")
    Write-Host (T "     (Si no vas a instalar modulos KSU despues)" "     (If you are not installing KSU modules afterwards)") -ForegroundColor DarkGray
    Write-Host (T "  3) Limpieza base sin Bloque 4 HOS4 (120 apps + GetApps opcional) + ART" "  3) Base debloat without Block 4 HOS4 (120 apps + optional GetApps) + ART")
    Write-Host (T "     (Conserva AICore, Android System Intelligence, Google Calendar, YGPS, etc.)" "     (Keeps AICore, Android System Intelligence, Google Calendar, YGPS, etc.)") -ForegroundColor DarkGray
    Write-Host (T "  T) Restaurar Telefonia Xiaomi y eliminar Google (SOLO ROM GLOBAL MI, NO EEA)" "  T) Restore Xiaomi Telephony & remove Google (GLOBAL MI ROM ONLY, NOT EEA)")
    Write-Host (T "     (Restaura MiuiContacts/InCallUI/Messages de /product sin modulo KSU)" "     (Restores stock /product MiuiContacts/InCallUI/Messages without a KSU module)") -ForegroundColor DarkGray
    Write-Host (T "  G) Eliminar solo GetApps (com.xiaomi.mipicks) tras actualizar apps del sistema" "  G) Remove GetApps only (com.xiaomi.mipicks) after updating system apps")
    Write-Host (T "     (NO desinstala ninguna otra app; reversible con opcion 7)" "     (Uninstalls NOTHING else; reversible via option 7)") -ForegroundColor DarkGray
    Write-Host (T "  E) Limpieza extra avanzada (Grupo 1, 2A/2B/2C, AdServices, ARCore y DNS Privado)" "  E) Advanced extra clean (Group 1, 2A/2B/2C, AdServices, ARCore & Private DNS)")
    Write-Host (T "     (Submenu con descripcion detallada, persistencia en reinicios y deshacer)" "     (Submenu with detailed description, reboot persistence & undo option)") -ForegroundColor DarkGray
    Write-Host ""
    Write-Host (T " [PASO 2: POST-MODULOS KSU Y COMPILACION ART SPEED FINAL]" " [STEP 2: POST-KSU MODULES & FINAL ART SPEED COMPILATION]") -ForegroundColor Cyan
    Write-Host (T "  4) Arreglar HyperOS 4 Rust Launcher Mod para POCO (hyperos_rust_launcher_mod)" "  4) Fix HyperOS 4 Rust Launcher Mod for POCO (hyperos_rust_launcher_mod)")
    Write-Host (T "     (Agrega system.prop, whiteout MiLauncherGlobal y FINDER_ACCESS Android 17)" "     (Adds system.prop, MiLauncherGlobal whiteout & Android 17 FINDER_ACCESS)") -ForegroundColor DarkGray
    Write-Host (T "  5) Compilar ART speed: apps core + todas tus apps de usuario (-3)" "  5) Compile ART speed: core apps + all your user apps (-3)")
    Write-Host (T "     (NO desinstala nada; ejecutar al final tras instalar mods y tus apps)" "     (Uninstalls NOTHING; run last after installing mods and your apps)") -ForegroundColor DarkGray
    Write-Host (T "  6) Compilar ART speed: solo apps core de interfaz y modulos" "  6) Compile ART speed: core UI and module apps only")
    Write-Host (T "  U) Activar Instalar via USB y Depuracion USB (Ajustes de seguridad)" "  U) Enable Install via USB & USB Debugging (Security Settings)")
    Write-Host (T "     (Via root, sin depender de Cuenta Mi / tarjeta SIM)" "     (Via root, without needing Mi Account / SIM card)") -ForegroundColor DarkGray
    Write-Host (T "  P) Eliminar instalador duplicado de Xiaomi (com.miui.global.packageinstaller)" "  P) Remove duplicate Xiaomi installer (com.miui.global.packageinstaller)")
    Write-Host (T "     (Solo si usas NewUI Package Installer V3; verifica antes que este activo)" "     (Only if using NewUI Package Installer V3; verifies it is active first)") -ForegroundColor DarkGray
    Write-Host ""
    Write-Host (T " [RESTAURACION, REVERSION Y DIAGNOSTICO]" " [RESTORE, REVERT & DIAGNOSTICS]") -ForegroundColor Green
    Write-Host (T "  7) Restaurar apps desinstaladas / servicios MTK / restablecer ART" "  7) Restore uninstalled apps / MTK services / reset ART")
    Write-Host (T "  8) Revertir ajustes de sistema, 5G y bloqueo PAI (traced, misight, 5G y service.d) a stock" "  8) Revert system, 5G & PAI guard tweaks (traced, misight, 5G & service.d) to stock")
    Write-Host (T "  9) Ver estado actual del dispositivo (ROM, kernel, modulos, roles, MTK)" "  9) View current device status (ROM, kernel, modules, roles, MTK)")
    Write-Host (T "  D) Seleccionar dispositivo ADB (si hay mas de uno conectado)" "  D) Select ADB device (if more than one is connected)")
    Write-Host (T "  R) Actualizar estado de conexion ADB / Root" "  R) Refresh ADB / Root connection status")
    Write-Host (T "  L) Cambiar idioma a English" "  L) Switch language to Espanol")
    Write-Host (T "  0) Salir" "  0) Exit")
    Write-Host ""
    Write-Host "------------------------------------------------------------------------" -ForegroundColor DarkGray

    $choice = Read-MenuInput (T "Selecciona una opcion" "Select an option")
    if ($null -eq $choice) { break }

    $getAppsPrompt = T "Deseas eliminar tambien GetApps (com.xiaomi.mipicks)? (S = eliminar / N = conservar para actualizar apps del sistema)" "Do you also want to remove GetApps (com.xiaomi.mipicks)? (Y = remove / N = keep for system app updates)"
    $cancelMsg = T "Operacion cancelada." "Operation cancelled."

    switch ($choice.ToUpperInvariant()) {
        "1" {
            Write-Host ""
            Write-Host (T "ATENCION: Eliminara 129 apps (incluyendo Chrome, Mi Browser, Gmail, Maps," "WARNING: This will remove 129 apps (including Chrome, Mi Browser, Gmail, Maps,") -ForegroundColor Yellow
            Write-Host (T "YouTube, Fotos, Google News, Google Calendar, Android System Intelligence" "YouTube, Photos, Google News, Google Calendar, Android System Intelligence,") -ForegroundColor Yellow
            Write-Host (T "y apps comerciales) y aplicara los ajustes dejando ART para despues." "and commercial apps) and apply tweaks while leaving ART for later.") -ForegroundColor Yellow
            if (Confirm-Action (T "Deseas ejecutar la limpieza completa SIN compilar ART? (S/N)" "Run full debloat WITHOUT compiling ART? (Y/N)")) {
                $rmGetApps = Confirm-Action $getAppsPrompt
                if ($rmGetApps) { Invoke-Script01 -SkipArtCompile -RemoveGetApps } else { Invoke-Script01 -SkipArtCompile }
            } else {
                Write-Host $cancelMsg -ForegroundColor Gray
            }
            Pause-Return
        }
        "2" {
            Write-Host ""
            Write-Host (T "ATENCION: Eliminara 129 apps (incluyendo Chrome, Mi Browser, Gmail, Maps," "WARNING: This will remove 129 apps (including Chrome, Mi Browser, Gmail, Maps,") -ForegroundColor Yellow
            Write-Host (T "YouTube, Fotos, Google News, Google Calendar, Android System Intelligence" "YouTube, Photos, Google News, Google Calendar, Android System Intelligence,") -ForegroundColor Yellow
            Write-Host (T "y apps comerciales) y compilara ART speed en apps core. Telefono/Mensajes Google se conservan." "and commercial apps) and compile ART speed on core apps. Google Phone/Messages are kept.") -ForegroundColor Yellow
            if (Confirm-Action (T "Deseas ejecutar la limpieza completa + ART core? (S/N)" "Run full debloat + core ART? (Y/N)")) {
                $rmGetApps = Confirm-Action $getAppsPrompt
                if ($rmGetApps) { Invoke-Script01 -RemoveGetApps } else { Invoke-Script01 }
            } else {
                Write-Host $cancelMsg -ForegroundColor Gray
            }
            Pause-Return
        }
        "3" {
            Write-Host ""
            Write-Host (T "ATENCION: Eliminara 120 apps (bloques base, omitiendo los 9 paquetes extra" "WARNING: This will remove 120 apps (base blocks, skipping the 9 extra HOS4 EEA") -ForegroundColor Yellow
            Write-Host (T "de HOS4 EEA como AICore, Android System Intelligence y Google Calendar) y compilara ART." "packages such as AICore, Android System Intelligence, and Google Calendar) and compile ART.") -ForegroundColor Yellow
            if (Confirm-Action (T "Deseas ejecutar la limpieza base (120 apps) + ART core? (S/N)" "Run base debloat (120 apps) + core ART? (Y/N)")) {
                $rmGetApps = Confirm-Action $getAppsPrompt
                if ($rmGetApps) { Invoke-Script01 -SkipExtraHos4 -RemoveGetApps } else { Invoke-Script01 -SkipExtraHos4 }
            } else {
                Write-Host $cancelMsg -ForegroundColor Gray
            }
            Pause-Return
        }
        "4" {
            Write-Host ""
            Write-Host (T "Esta opcion parchea el modulo instalado hyperos_rust_launcher_mod para POCO:" "This option patches the installed hyperos_rust_launcher_mod module for POCO:") -ForegroundColor Yellow
            Write-Host (T "  - Crea system.prop con ro.miui.product.home=com.miui.home" "  - Creates system.prop with ro.miui.product.home=com.miui.home") -ForegroundColor Yellow
            Write-Host (T "  - Oculta /product/priv-app/MiLauncherGlobal via whiteout (no destructivo)" "  - Hides /product/priv-app/MiLauncherGlobal via whiteout (non-destructive)") -ForegroundColor Yellow
            Write-Host (T "  - Agrega FINDER_ACCESS a privapp-permissions-com.miui.home-mod.xml (Android 17)" "  - Adds FINDER_ACCESS to privapp-permissions-com.miui.home-mod.xml (Android 17)") -ForegroundColor Yellow
            Write-Host (T "  - Limpia la cache de escaneo de MiuiHome y MiLauncherGlobal" "  - Clears PackageManager scan cache for MiuiHome and MiLauncherGlobal") -ForegroundColor Yellow
            Write-Host (T "Todo queda dentro del modulo (desactivarlo en KernelSU Next restaura POCO Launcher)." "Everything stays inside the module (disabling it in KernelSU Next restores POCO Launcher).") -ForegroundColor Gray
            if (Confirm-Action (T "Ya instalaste hyperos_rust_launcher_mod (y DisableApkVerification) en KernelSU Next? (S/N)" "Have you already installed hyperos_rust_launcher_mod (and DisableApkVerification) in KernelSU Next? (Y/N)")) {
                Invoke-Script01 -OnlyFixRustLauncherPoco
            } else {
                Write-Host $cancelMsg -ForegroundColor Gray
            }
            Pause-Return
        }
        "5" {
            Invoke-Script01 -OnlyArtCompile -CompileUserApps
            Pause-Return
        }
        "6" {
            Invoke-Script01 -OnlyArtCompile
            Pause-Return
        }
        "7" {
            Show-RestoreSubmenu
        }
        "8" {
            Write-Host ""
            Write-Host (T "Esta opcion restaurara persist.traced.enable=1, persist.sys.misight.detectswtich=1," "This option will restore persist.traced.enable=1, persist.sys.misight.detectswtich=1,") -ForegroundColor Yellow
            Write-Host (T "eliminara power_center_5g_save_mode y retirara el guardian PAI (/data/adb/service.d/block_pai_hos4.sh)." "delete power_center_5g_save_mode, and remove the PAI guard (/data/adb/service.d/block_pai_hos4.sh).") -ForegroundColor Yellow
            if (Confirm-Action (T "Deseas revertir estos ajustes a valores stock? (S/N)" "Revert these tweaks back to stock values? (Y/N)")) {
                Invoke-Script02
            } else {
                Write-Host $cancelMsg -ForegroundColor Gray
            }
            Pause-Return
        }
        "9" {
            Show-DeviceDiagnostics
            Pause-Return
        }
        "T" {
            Write-Host ""
            Write-Host (T "AVISO IMPORTANTE: Esta opcion es SOLO PARA ROM GLOBAL (MI, ej. OS4.0.2.0.XOJMIXM), NO PARA EEA (EU)." "IMPORTANT NOTICE: This option is ONLY FOR GLOBAL (MI, e.g. OS4.0.2.0.XOJMIXM) ROMs, NOT EEA (EU).") -ForegroundColor Yellow
            Write-Host (T "  - En EEA, Telefono/InCallUI de Xiaomi NO vienen en /product: usa el modulo KSU Xiaomi_Dialer_InCallUI_Messages_HOS4_EEA." "  - On EEA, Xiaomi Phone/InCallUI are NOT shipped in /product: use the KSU module Xiaomi_Dialer_InCallUI_Messages_HOS4_EEA.") -ForegroundColor Yellow
            Write-Host (T "  - En Global verificara que los 3 APKs existan antes de retirar Dialer/Messages/Contacts de Google." "  - On Global it will verify all 3 stock APKs exist before removing Google Dialer/Messages/Contacts.") -ForegroundColor Yellow
            if (Confirm-Action (T "Ejecutar restauracion de Telefonia Xiaomi (solo Global, no EEA)? (S/N)" "Run Xiaomi Telephony restore (Global only, not EEA)? (Y/N)")) {
                Invoke-Script01 -OnlySwitchXiaomiTelephonyGlobal
            } else {
                Write-Host $cancelMsg -ForegroundColor Gray
            }
            Pause-Return
        }
        "G" {
            Write-Host ""
            Write-Host (T "Esta opcion eliminara unicamente GetApps (com.xiaomi.mipicks) y sus actualizaciones." "This option will remove only GetApps (com.xiaomi.mipicks) and its updates.") -ForegroundColor Yellow
            Write-Host (T "Util tras actualizar XMSF/SecurityAdd/Galeria; no toca ninguna otra app y es reversible con la opcion 7." "Useful after updating XMSF/SecurityAdd/Gallery; touches no other app and is reversible via option 7.") -ForegroundColor Gray
            if (Confirm-Action (T "Deseas eliminar GetApps (com.xiaomi.mipicks)? (S/N)" "Do you want to remove GetApps (com.xiaomi.mipicks)? (Y/N)")) {
                Invoke-Script01 -OnlyRemoveGetApps
            } else {
                Write-Host $cancelMsg -ForegroundColor Gray
            }
            Pause-Return
        }
        "E" {
            Show-ExtraCleanSubmenu
        }
        "U" {
            Write-Host ""
            Write-Host (T "Esta opcion activara por root:" "This option will enable via root:") -ForegroundColor Yellow
            Write-Host (T "  - Instalar via USB (persist.security.adbinstall=1)" "  - Install via USB (persist.security.adbinstall=1)") -ForegroundColor Yellow
            Write-Host (T "  - Depuracion USB Ajustes de seguridad (persist.security.adbinput=1 / security_adb_install_enable=1)" "  - USB Debugging Security Settings (persist.security.adbinput=1 / security_adb_install_enable=1)") -ForegroundColor Yellow
            if (Confirm-Action (T "Deseas activar estos ajustes USB/ADB por root? (S/N)" "Enable these USB/ADB security settings via root? (Y/N)")) {
                Invoke-Script01 -OnlyEnableAdbUsbSecurity
            } else {
                Write-Host $cancelMsg -ForegroundColor Gray
            }
            Pause-Return
        }
        "P" {
            Write-Host ""
            Write-Host (T "Esta opcion eliminara el instalador duplicado de Xiaomi (com.miui.global.packageinstaller)." "This option will remove the duplicate Xiaomi installer (com.miui.global.packageinstaller).") -ForegroundColor Yellow
            Write-Host (T "Verifica primero que NewUI Package Installer V3 (com.google.android.packageinstaller) este activo y es reversible con la opcion 7." "First verifies NewUI Package Installer V3 (com.google.android.packageinstaller) is active, and is reversible via option 7.") -ForegroundColor Gray
            if (Confirm-Action (T "Deseas eliminar com.miui.global.packageinstaller? (S/N)" "Remove com.miui.global.packageinstaller? (Y/N)")) {
                Invoke-Script01 -OnlyRemoveMiuiInstaller
            } else {
                Write-Host $cancelMsg -ForegroundColor Gray
            }
            Pause-Return
        }
        "D" {
            Select-AdbDevice
            Pause-Return
        }
        "R" {
            # Vuelve al inicio del bucle para refrescar el estado en la cabecera
        }
        "L" {
            $script:CurrentLang = if ($script:CurrentLang -eq "en") { "es" } else { "en" }
        }
        "0" {
            Write-Host ""
            Write-Host (T "Saliendo del menu. Hasta pronto!" "Exiting menu. See you soon!") -ForegroundColor Cyan
            break
        }
        default {
            Write-Host ""
            Write-Host (T "Opcion no valida. Elige una opcion del menu (0-9, T, G, E, U, P, D, R o L)." "Invalid option. Choose a menu option (0-9, T, G, E, U, P, D, R, or L).") -ForegroundColor Yellow
            Pause-Return
        }
    }

    if ($choice -eq "0") { break }
}

exit 0
