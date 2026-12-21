param(
    [string]$Serial = "",
    [ValidateSet("es", "en")]
    [string]$Lang = "es"
)

$isEn = ($Lang -eq "en")
function T { param([string]$Es, [string]$En) if ($isEn) { return $En } return $Es }

$adbArgs = @()
if ($Serial) { $adbArgs += @("-s", $Serial) }

if (-not (Get-Command adb -ErrorAction SilentlyContinue)) {
    Write-Host (T "ERROR: No se encontro 'adb' en el PATH. Instala Android Platform-Tools y vuelve a intentarlo." "ERROR: 'adb' was not found in PATH. Install Android Platform-Tools and try again.") -ForegroundColor Red
    exit 1
}

& adb start-server 2>$null | Out-Null
$adbStateLines = @(& adb @adbArgs get-state 2>&1 | ForEach-Object { $_.ToString().Trim() } | Where-Object { $_ -and $_ -notmatch '^\*' })
$adbStateLast = if ($adbStateLines.Count -gt 0) { $adbStateLines[-1] } else { "" }
if ($LASTEXITCODE -ne 0 -or $adbStateLast -ne "device") {
    Write-Host (T "ERROR: No hay un dispositivo ADB autorizado conectado ($adbStateLast)." "ERROR: No authorized ADB device connected ($adbStateLast).") -ForegroundColor Red
    Write-Host (T "Activa Depuracion USB y verifica con: adb devices (o usa -Serial <id> si hay varios dispositivos)." "Enable USB Debugging and check with: adb devices (or pass -Serial <id> if multiple devices are connected).") -ForegroundColor Yellow
    exit 1
}

$rootCheck = (& adb @adbArgs shell "su -c id" 2>&1) -join "`n"
if ($LASTEXITCODE -ne 0 -or $rootCheck -notmatch "uid=0\(") {
    Write-Host (T "ERROR: No se obtuvo acceso root via 'adb shell su -c id'." "ERROR: Could not obtain root access via 'adb shell su -c id'.") -ForegroundColor Red
    Write-Host (T "Abre KernelSU Next -> Superusuario y concede permiso root a 'Shell' (com.android.shell, UID 2000)." "Open KernelSU Next -> Superuser and grant root permission to 'Shell' (com.android.shell, UID 2000).") -ForegroundColor Yellow
    exit 1
}

Write-Host (T "=== Revirtiendo ajustes de sistema, 5G y bloqueo PAI a valores stock ===" "=== Reverting system, 5G, and PAI guard tweaks to stock values ===") -ForegroundColor Yellow

$header = "su -c '`nSCRIPT_LANG=$Lang`n"
$body = @'
setprop persist.traced.enable 1
start traced 2>/dev/null || true
start traced_probes 2>/dev/null || true
setprop persist.sys.misight.detectswtich 1
setprop persist.sys.misight.ue_mode on
start misight 2>/dev/null || true
settings put global send_action_app_error 1
settings delete system power_center_5g_save_mode
rm -f /data/adb/service.d/block_pai_hos4.sh 2>/dev/null || true
if [ -f /data/adb/service.d/hos4_extra_clean_persist.sh ] || [ -f /data/adb/.hos4_extra_g1 ] || [ -f /data/adb/.hos4_disable_arcore ]; then
  rm -f /data/adb/service.d/hos4_extra_clean_persist.sh /data/adb/.hos4_extra_g1 /data/adb/.hos4_disable_arcore 2>/dev/null || true
  setprop persist.vendor.connsys.coredump.mode 1
  setprop vendor.mtklog.enabled.mobile_log_d 1
  settings put global personalized_ad_enabled 2
  settings put global upload_apk_enable 1
  settings put global activity_starts_logging_enabled 1
  device_config set_sync_disabled_for_tests none >/dev/null 2>&1 || true
  for k in global_kill_switch adid_kill_switch topics_kill_switch measurement_kill_switch fledge_select_ads_kill_switch fledge_custom_audience_service_kill_switch background_jobs_logging_kill_switch adservice_enabled; do
    device_config delete adservices "$k" >/dev/null 2>&1 || true
  done
fi

if [ "$SCRIPT_LANG" = "en" ]; then
  echo "System, 5G, PAI guard, and Extra Clean persistence guard settings restored to stock."
else
  echo "Ajustes de sistema, 5G, guardian PAI y guardian de Limpieza Extra restaurados a stock."
fi
'@

$remoteScript = $header + $body + "`n'`n"
$remoteScript -replace "`r", "" | & adb @adbArgs shell sh
if ($LASTEXITCODE -ne 0) {
    Write-Host (T "El script termino con errores (codigo $LASTEXITCODE). Revisa la salida anterior." "The script exited with errors (code $LASTEXITCODE). Check the output above.") -ForegroundColor Red
    exit $LASTEXITCODE
}

Write-Host (T "Listo. Reinicia el equipo para aplicar los valores stock." "Done. Reboot the device to apply stock values.") -ForegroundColor Green
Write-Host (T "Para restaurar apps de sistema: adb shell cmd package install-existing <paquete>" "To restore system apps: adb shell cmd package install-existing <package>") -ForegroundColor Gray
Write-Host (T "Para revertir tambien la Limpieza Extra (MIS, Antivirus, XMSF, Grupo 2C/ARCore, AdServices, providers y AdGuard DNS): usa opcion E -> 8 del menu (o -OnlyRevertExtraClean)." "To also revert Extra Clean (MIS, Antivirus, XMSF, Group 2C/ARCore, AdServices, providers & AdGuard DNS): use menu option E -> 8 (or -OnlyRevertExtraClean).") -ForegroundColor Gray
Write-Host (T "Para apps Xiaomi/Google de /product/data-app/ (Brujula, Escaner, Google News, etc.), consulta la seccion 5.1 de la guia." "For Xiaomi/Google apps in /product/data-app/ (Compass, Scanner, Google News, etc.), see Section 5.1 of the guide.") -ForegroundColor Gray
Write-Host (T 'Para restablecer ART de una app: adb shell "su -c ''cmd package compile --reset <paquete>''"' 'To reset ART compilation for an app: adb shell "su -c ''cmd package compile --reset <package>''"') -ForegroundColor Gray
