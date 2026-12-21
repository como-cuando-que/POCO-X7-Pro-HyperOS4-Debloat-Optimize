param(
    [string]$Serial = "",
    [ValidateSet("es", "en")]
    [string]$Lang = "es",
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
    [string]$PrivateDnsHost = "dns.adguard-dns.com",
    [switch]$OnlyExtraCleanAll,
    [switch]$OnlyRevertExtraClean
)

$isEn = ($Lang -eq "en")
function T { param([string]$Es, [string]$En) if ($isEn) { return $En } return $Es }

$adbArgs = @()
if ($Serial) { $adbArgs += @("-s", $Serial) }

$onlyCount = @(
    $OnlyArtCompile, $OnlyFixRustLauncherPoco, $OnlySwitchXiaomiTelephonyGlobal,
    $OnlyRemoveGetApps, $OnlyEnableAdbUsbSecurity, $OnlyRemoveMiuiInstaller,
    $OnlyExtraCleanGroup1, $OnlyExtraCleanAntivirus, $OnlyExtraCleanXmsf,
    $OnlyExtraCleanOptApps, $OnlySetPrivateDns, $OnlyExtraCleanAll,
    $OnlyRevertExtraClean | Where-Object { $_ }
).Count
if ($onlyCount -gt 1) {
    Write-Host (T "ERROR: No combines multiples flags -Only* en la misma ejecucion." "ERROR: Do not combine multiple -Only* flags in the same run.") -ForegroundColor Red
    exit 1
}

$dnsHostSafe = $PrivateDnsHost
if ($null -eq $dnsHostSafe) { $dnsHostSafe = "" }
$dnsHostSafe = $dnsHostSafe.Trim()
if ($OnlySetPrivateDns) {
    if (-not $dnsHostSafe) {
        $dnsHostSafe = "dns.adguard-dns.com"
    } elseif ($dnsHostSafe -match '^(opportunistic|auto|stock|off)$') {
        $dnsHostSafe = $dnsHostSafe.ToLowerInvariant()
    } elseif ($dnsHostSafe -notmatch '^[A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?(\.[A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?)+$') {
        Write-Host (T "ERROR: Hostname de DNS Privado invalido: '$dnsHostSafe'. Usa un dominio valido (ej. dns.adguard-dns.com) o opportunistic/off." "ERROR: Invalid Private DNS hostname: '$dnsHostSafe'. Use a valid domain (e.g. dns.adguard-dns.com) or opportunistic/off.") -ForegroundColor Red
        exit 1
    }
} else {
    $dnsHostSafe = "dns.adguard-dns.com"
}

if ($OnlyArtCompile -and $SkipArtCompile -and -not $CompileUserApps) {
    Write-Host (T "Aviso: Con -OnlyArtCompile y -SkipArtCompile sin -CompileUserApps no hay tareas por ejecutar." "Notice: With -OnlyArtCompile and -SkipArtCompile without -CompileUserApps there are no tasks to run.") -ForegroundColor Yellow
    exit 0
}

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

if ($OnlyFixRustLauncherPoco) {
    Write-Host (T "=== HyperOS 4 Global / EEA (OS4.0.2.0 / OS4.0.1.0) - Fix HyperOS 4 Rust Launcher Mod para POCO ===" "=== HyperOS 4 Global / EEA (OS4.0.2.0 / OS4.0.1.0) - POCO Fix for HyperOS 4 Rust Launcher Mod ===") -ForegroundColor Cyan
} elseif ($OnlySwitchXiaomiTelephonyGlobal) {
    Write-Host (T "=== HyperOS 4 Global (MI) - Restaurar Telefonia Xiaomi y Eliminar Google (SOLO GLOBAL, NO EEA) ===" "=== HyperOS 4 Global (MI) - Restore Xiaomi Telephony & Remove Google (GLOBAL ONLY, NOT EEA) ===") -ForegroundColor Cyan
} elseif ($OnlyRemoveGetApps) {
    Write-Host (T "=== HyperOS 4 - Eliminar solo GetApps (com.xiaomi.mipicks) ===" "=== HyperOS 4 - Remove GetApps Only (com.xiaomi.mipicks) ===") -ForegroundColor Cyan
} elseif ($OnlyEnableAdbUsbSecurity) {
    Write-Host (T "=== HyperOS 4 - Activar Instalar via USB y Depuracion USB (Ajustes de seguridad) ===" "=== HyperOS 4 - Enable Install via USB & USB Debugging (Security Settings) ===") -ForegroundColor Cyan
} elseif ($OnlyRemoveMiuiInstaller) {
    Write-Host (T "=== HyperOS 4 - Eliminar instalador duplicado de Xiaomi (com.miui.global.packageinstaller) ===" "=== HyperOS 4 - Remove Duplicate Xiaomi Installer (com.miui.global.packageinstaller) ===") -ForegroundColor Cyan
} elseif ($OnlyExtraCleanGroup1) {
    Write-Host (T "=== HyperOS 4 - Limpieza Extra Grupo 1 (Ads/APK/AdServices, MIS, 6 daemons, 7 providers + persistencia) ===" "=== HyperOS 4 - Extra Clean Group 1 (Ads/APK/AdServices, MIS, 6 daemons, 7 providers + persistence) ===") -ForegroundColor Cyan
} elseif ($OnlyExtraCleanAntivirus) {
    Write-Host (T "=== HyperOS 4 - Limpieza Extra Grupo 2A (Pareja Antivirus: GuardService + GuardProvider) ===" "=== HyperOS 4 - Extra Clean Group 2A (Antivirus pair: GuardService + GuardProvider) ===") -ForegroundColor Cyan
} elseif ($OnlyExtraCleanXmsf) {
    Write-Host (T "=== HyperOS 4 - Limpieza Extra Grupo 2B (Pareja Mi Push: XMSFKeeper -> XMSF) ===" "=== HyperOS 4 - Extra Clean Group 2B (Mi Push pair: XMSFKeeper -> XMSF) ===") -ForegroundColor Cyan
} elseif ($OnlyExtraCleanOptApps) {
    Write-Host (T "=== HyperOS 4 - Limpieza Extra Grupo 2C (6 apps opcionales + bloqueo persistente ARCore) ===" "=== HyperOS 4 - Extra Clean Group 2C (6 optional apps + persistent ARCore guard) ===") -ForegroundColor Cyan
} elseif ($OnlySetPrivateDns) {
    Write-Host (T "=== HyperOS 4 - Configurar DNS Privado DoT ($dnsHostSafe) ===" "=== HyperOS 4 - Configure Private DNS DoT ($dnsHostSafe) ===") -ForegroundColor Cyan
} elseif ($OnlyExtraCleanAll) {
    Write-Host (T "=== HyperOS 4 - Limpieza Extra Completa (Grupo 1 + 2A + 2B + 2C + persistencia) ===" "=== HyperOS 4 - Full Extra Clean (Group 1 + 2A + 2B + 2C + persistence) ===") -ForegroundColor Cyan
} elseif ($OnlyRevertExtraClean) {
    Write-Host (T "=== HyperOS 4 - Revertir TODA la Limpieza Extra (orden inverso seguro) ===" "=== HyperOS 4 - Revert ALL Extra Clean (safe reverse order) ===") -ForegroundColor Yellow
} elseif ($OnlyArtCompile) {
    Write-Host (T "=== HyperOS 4 Global / EEA (OS4.0.2.0 / OS4.0.1.0) + EVONIX 4.6.1 - Solo Compilacion ART speed ===" "=== HyperOS 4 Global / EEA (OS4.0.2.0 / OS4.0.1.0) + EVONIX 4.6.1 - ART speed Compilation Only ===") -ForegroundColor Cyan
} else {
    Write-Host (T "=== HyperOS 4 Global / EEA (OS4.0.2.0 / OS4.0.1.0) + EVONIX 4.6.1 - Limpieza y Optimizacion Activa ===" "=== HyperOS 4 Global / EEA (OS4.0.2.0 / OS4.0.1.0) + EVONIX 4.6.1 - Debloat & Active Optimization ===") -ForegroundColor Cyan
}

$onlyFixLchFlag     = if ($OnlyFixRustLauncherPoco) { "1" } else { "0" }
$onlyXiaomiTelFlg   = if ($OnlySwitchXiaomiTelephonyGlobal) { "1" } else { "0" }
$onlyRmGetAppsFlg   = if ($OnlyRemoveGetApps) { "1" } else { "0" }
$onlyAdbUsbSecFlg   = if ($OnlyEnableAdbUsbSecurity) { "1" } else { "0" }
$onlyRmMiuiInstFlg  = if ($OnlyRemoveMiuiInstaller) { "1" } else { "0" }
$onlyExtraG1Flg     = if ($OnlyExtraCleanGroup1) { "1" } else { "0" }
$onlyExtraAvFlg     = if ($OnlyExtraCleanAntivirus) { "1" } else { "0" }
$onlyExtraXmsfFlg   = if ($OnlyExtraCleanXmsf) { "1" } else { "0" }
$onlyExtraOptFlg    = if ($OnlyExtraCleanOptApps) { "1" } else { "0" }
$onlyPrivDnsFlg     = if ($OnlySetPrivateDns) { "1" } else { "0" }
$onlyExtraAllFlg    = if ($OnlyExtraCleanAll) { "1" } else { "0" }
$onlyRevertExtraFlg = if ($OnlyRevertExtraClean) { "1" } else { "0" }
$onlyAnyExtra       = ($OnlyExtraCleanGroup1 -or $OnlyExtraCleanAntivirus -or $OnlyExtraCleanXmsf -or $OnlyExtraCleanOptApps -or $OnlySetPrivateDns -or $OnlyExtraCleanAll -or $OnlyRevertExtraClean)
$onlyArtFlag        = if ($OnlyArtCompile) { "1" } else { "0" }
$extraHos4Flag      = if ($SkipExtraHos4) { "0" } else { "1" }
$removeGetAppsFlg   = if ($RemoveGetApps) { "1" } else { "0" }
$artFlag            = if ($SkipArtCompile -or $OnlyFixRustLauncherPoco -or $OnlySwitchXiaomiTelephonyGlobal -or $OnlyRemoveGetApps -or $OnlyEnableAdbUsbSecurity -or $OnlyRemoveMiuiInstaller -or $onlyAnyExtra) { "0" } else { "1" }
$userArtFlag        = if ($CompileUserApps -and -not $OnlyFixRustLauncherPoco -and -not $OnlySwitchXiaomiTelephonyGlobal -and -not $OnlyRemoveGetApps -and -not $OnlyEnableAdbUsbSecurity -and -not $OnlyRemoveMiuiInstaller -and -not $onlyAnyExtra) { "1" } else { "0" }

$header = "su -c '`nSCRIPT_LANG=$Lang`nONLY_FIX_LAUNCHER=$onlyFixLchFlag`nONLY_XIAOMI_TEL_GLOBAL=$onlyXiaomiTelFlg`nONLY_REMOVE_GETAPPS=$onlyRmGetAppsFlg`nONLY_ADB_USB_SEC=$onlyAdbUsbSecFlg`nONLY_REMOVE_MIUI_INST=$onlyRmMiuiInstFlg`nONLY_EXTRA_G1=$onlyExtraG1Flg`nONLY_EXTRA_AV=$onlyExtraAvFlg`nONLY_EXTRA_XMSF=$onlyExtraXmsfFlg`nONLY_EXTRA_OPT=$onlyExtraOptFlg`nONLY_PRIVATE_DNS=$onlyPrivDnsFlg`nPRIVATE_DNS_HOST=$dnsHostSafe`nONLY_EXTRA_ALL=$onlyExtraAllFlg`nONLY_REVERT_EXTRA=$onlyRevertExtraFlg`nONLY_ART=$onlyArtFlag`nDO_EXTRA_HOS4=$extraHos4Flag`nDO_REMOVE_GETAPPS=$removeGetAppsFlg`nDO_ART=$artFlag`nDO_USER_ART=$userArtFlag`n"

$body = @'
msg() {
  if [ "$SCRIPT_LANG" = "en" ]; then
    printf "%s\n" "$2"
  else
    printf "%s\n" "$1"
  fi
}

if [ "$ONLY_FIX_LAUNCHER" = "1" ]; then
  msg "=== FIX HYPEROS 4 RUST LAUNCHER MOD (hyperos_rust_launcher_mod) PARA POCO ===" \
      "=== POCO FIX FOR HYPEROS 4 RUST LAUNCHER MOD (hyperos_rust_launcher_mod) ==="
  found=0
  for MOD in /data/adb/modules/hyperos_rust_launcher_mod /data/adb/modules_update/hyperos_rust_launcher_mod; do
    [ -d "$MOD" ] || continue
    if [ ! -f "$MOD/system/product/priv-app/MiuiHome/MiuiHome.apk" ]; then
      msg "ERROR: Se encontro $MOD pero falta system/product/priv-app/MiuiHome/MiuiHome.apk. Abortando para no ocultar POCO Launcher." \
          "ERROR: Found $MOD but system/product/priv-app/MiuiHome/MiuiHome.apk is missing. Aborting to avoid hiding POCO Launcher."
      exit 1
    fi
    found=$((found+1))
    msg "Parcheando modulo en: $MOD" "Patching module at: $MOD"

    # 1. Fijar ro.miui.product.home=com.miui.home en system.prop (conservando otras propiedades)
    SPROP="$MOD/system.prop"
    if [ -f "$SPROP" ]; then
      if grep -q "^ro\.miui\.product\.home=" "$SPROP"; then
        TMP_SP="${SPROP}.tmp"
        : > "$TMP_SP"
        while IFS= read -r line || [ -n "$line" ]; do
          case "$line" in
            ro.miui.product.home=*) printf "ro.miui.product.home=com.miui.home\n" >> "$TMP_SP" ;;
            *) printf "%s\n" "$line" >> "$TMP_SP" ;;
          esac
        done < "$SPROP"
        mv -f "$TMP_SP" "$SPROP"
      else
        printf "ro.miui.product.home=com.miui.home\n" >> "$SPROP"
      fi
    else
      printf "ro.miui.product.home=com.miui.home\n" > "$SPROP"
    fi
    chmod 0644 "$SPROP"
    chown root:root "$SPROP"
    echo "  OK: system.prop -> ro.miui.product.home=com.miui.home"

    # 2. Ocultar /product/priv-app/MiLauncherGlobal via whiteout para que PKMSImpl no ignore MiuiHome en POCO
    WO_TARGET="$MOD/system/product/priv-app/MiLauncherGlobal"
    rm -rf "$WO_TARGET"
    if [ -d /data/adb/modules/hybrid_mount ] && [ ! -f /data/adb/modules/hybrid_mount/disable ] && [ ! -f /data/adb/modules/hybrid_mount/remove ]; then
      mkdir -p "$WO_TARGET"
      : > "$WO_TARGET/.remove"
      chmod 0755 "$WO_TARGET"
      chmod 0644 "$WO_TARGET/.remove"
      chown -R root:root "$WO_TARGET"
      msg "  OK: Whiteout Hybrid-Mount creado ($WO_TARGET/.remove)" \
          "  OK: Hybrid-Mount whiteout created ($WO_TARGET/.remove)"
    else
      mknod "$WO_TARGET" c 0 0
      chmod 0000 "$WO_TARGET"
      chown root:root "$WO_TARGET"
      msg "  OK: Whiteout OverlayFS estandar creado (mknod c 0 0 en $WO_TARGET)" \
          "  OK: Standard OverlayFS whiteout created (mknod c 0 0 at $WO_TARGET)"
    fi

    # 3. Asegurar FINDER_ACCESS (signature|privileged en Android 17) en privapp-permissions-com.miui.home-mod.xml
    XML="$MOD/system/product/etc/permissions/privapp-permissions-com.miui.home-mod.xml"
    if [ -f "$XML" ]; then
      if ! grep -q "com.mi.appfinder.normal.permission.FINDER_ACCESS" "$XML"; then
        TMP_XML="${XML}.tmp"
        : > "$TMP_XML"
        while IFS= read -r line || [ -n "$line" ]; do
          case "$line" in
            *"</privapp-permissions>"*)
              printf "        <permission name=\"com.mi.appfinder.normal.permission.FINDER_ACCESS\" />\n" >> "$TMP_XML"
              ;;
          esac
          printf "%s\n" "$line" >> "$TMP_XML"
        done < "$XML"
        mv -f "$TMP_XML" "$XML"
        msg "  OK: FINDER_ACCESS agregado a privapp-permissions-com.miui.home-mod.xml" \
            "  OK: FINDER_ACCESS added to privapp-permissions-com.miui.home-mod.xml"
      else
        msg "  OK: FINDER_ACCESS ya estaba presente en privapp-permissions-com.miui.home-mod.xml" \
            "  OK: FINDER_ACCESS was already present in privapp-permissions-com.miui.home-mod.xml"
      fi
      chmod 0644 "$XML"
      chown root:root "$XML"
    else
      msg "  AVISO: No se encontro $XML; verifica que el modulo incluya su allowlist privapp." \
          "  WARNING: $XML not found; make sure the module includes its privapp allowlist."
    fi
  done

  if [ "$found" -eq 0 ]; then
    msg "ERROR: No se encontro el modulo hyperos_rust_launcher_mod en /data/adb/modules ni en /data/adb/modules_update." \
        "ERROR: Module hyperos_rust_launcher_mod not found in /data/adb/modules or /data/adb/modules_update."
    msg "Instala primero HyperOS 4 Launcher Mod (Rust/Flutter) en KernelSU Next y vuelve a ejecutar esta opcion." \
        "Install HyperOS 4 Launcher Mod (Rust/Flutter) in KernelSU Next first, then run this option again."
    exit 1
  fi

  # 4. Aviso no bloqueante sobre DisableApkVerification
  if [ ! -d /data/adb/modules/DisableApkVerification ] && [ ! -d /data/adb/modules_update/DisableApkVerification ]; then
    msg "  AVISO: No se detecto el modulo DisableApkVerification. Este mod suele requerir parche de verificacion de firmas." \
        "  WARNING: DisableApkVerification module not detected. This mod usually requires an APK signature verification patch."
  fi

  # 5. Limpiar cache de escaneo de PackageManager para MiuiHome y MiLauncherGlobal
  cleared=0
  for f in /data/system/package_cache/*/*; do
    case "$f" in
      *MiuiHome-*|*MiLauncherGlobal-*)
        if rm -f "$f"; then
          cleared=$((cleared+1))
          msg "  OK: Cache limpiado -> $f" "  OK: Cleared cache -> $f"
        fi
        ;;
    esac
  done
  echo "LAUNCHER_FIX_OK=1 MODS_PATCHED=$found CACHE_CLEARED=$cleared"
  exit 0
fi

if [ "$ONLY_XIAOMI_TEL_GLOBAL" = "1" ]; then
  msg "=== RESTAURAR TELEFONIA XIAOMI Y ELIMINAR GOOGLE (SOLO ROM GLOBAL MI, NO EEA) ===" \
      "=== RESTORE XIAOMI TELEPHONY & REMOVE GOOGLE (GLOBAL MI ROM ONLY, NOT EEA) ==="

  ROM_INC=$(getprop ro.build.version.incremental)
  PROD_NAME=$(getprop ro.product.name)
  case "$ROM_INC:$PROD_NAME" in
    *EUXM*|*_eea*)
      msg "ERROR: Detectada ROM EEA ($ROM_INC / $PROD_NAME). Esta opcion es SOLO para ROM Global (MI, ej. OS4.0.2.0.XOJMIXM), NO para EEA." \
          "ERROR: Detected EEA ROM ($ROM_INC / $PROD_NAME). This option is ONLY for Global (MI, e.g. OS4.0.2.0.XOJMIXM) ROMs, NOT EEA."
      msg "En EEA los APKs stock de Telefono/InCallUI no vienen en /product; usa el modulo KSU Xiaomi_Dialer_InCallUI_Messages_HOS4_EEA." \
          "On EEA stock Phone/InCallUI APKs are not shipped in /product; use the KSU module Xiaomi_Dialer_InCallUI_Messages_HOS4_EEA."
      exit 1
      ;;
  esac

  for apk in \
    /product/priv-app/MIUIContactsTGlobal/MIUIContactsTGlobal.apk \
    /product/priv-app/InCallUI/InCallUI.apk \
    /product/priv-app/MiuiMmsGlobal/MiuiMmsGlobal.apk
  do
    if [ ! -s "$apk" ]; then
      msg "ERROR: No se encontro APK Xiaomi valido en $apk ($ROM_INC / $PROD_NAME)." \
          "ERROR: Missing valid Xiaomi APK at $apk ($ROM_INC / $PROD_NAME)."
      msg "Esta ROM no incluye la suite de telefonia Xiaomi en /product (usa el modulo KSU en EEA). No se modifico nada." \
          "This ROM does not ship the Xiaomi telephony suite in /product (use the KSU module on EEA). Nothing was modified."
      exit 1
    fi
  done

  msg "1. Restaurando Telefono/Contactos, InCallUI y Mensajes nativos de Xiaomi..." \
      "1. Restoring native Xiaomi Phone/Contacts, InCallUI & Messages..."
  cmd package install-existing --user 0 com.android.contacts 2>&1
  cmd package install-existing --user 0 com.android.incallui 2>&1
  cmd package install-existing --user 0 com.android.mms 2>&1

  for xpkg in com.android.contacts com.android.incallui com.android.mms; do
    xpath=$(pm path "$xpkg" 2>/dev/null)
    if [ -z "$xpath" ]; then
      msg "ABORTANDO: $xpkg no quedo activo tras install-existing. No se desinstalaron las apps de Google." \
          "ABORTING: $xpkg failed to activate after install-existing. Google telephony apps were NOT uninstalled."
      exit 1
    fi
    echo "  OK: $xpkg -> $xpath"
  done

  msg "2. Asignando roles DIALER y SMS a Xiaomi y retirando telefonia Google..." \
      "2. Assigning DIALER & SMS roles to Xiaomi and removing Google telephony..."
  cmd role add-role-holder --user 0 android.app.role.DIALER com.android.contacts >/dev/null 2>&1 || true
  cmd role add-role-holder --user 0 android.app.role.SMS com.android.mms >/dev/null 2>&1 || true

  for gpkg in com.google.android.dialer com.google.android.apps.messaging com.google.android.contacts com.android.phone.cust.overlay.miui; do
    if pm path "$gpkg" >/dev/null 2>&1; then
      res=$(pm uninstall --user 0 "$gpkg" 2>&1)
      echo "  $gpkg -> $res"
    else
      echo "  $gpkg -> already absent"
    fi
  done

  cmd role add-role-holder --user 0 android.app.role.DIALER com.android.contacts >/dev/null 2>&1 || true
  cmd role add-role-holder --user 0 android.app.role.SMS com.android.mms >/dev/null 2>&1 || true
  echo "DIALER=$(cmd role get-role-holders --user 0 android.app.role.DIALER 2>/dev/null) | SMS=$(cmd role get-role-holders --user 0 android.app.role.SMS 2>/dev/null)"
  echo "XIAOMI_TELEPHONY_GLOBAL_OK=1"
  exit 0
fi

if [ "$ONLY_REMOVE_GETAPPS" = "1" ]; then
  msg "=== ELIMINANDO GETAPPS (com.xiaomi.mipicks) ===" \
      "=== REMOVING GETAPPS (com.xiaomi.mipicks) ==="
  if ! pm path com.xiaomi.mipicks >/dev/null 2>&1; then
    msg "GetApps (com.xiaomi.mipicks) ya no esta instalado." \
        "GetApps (com.xiaomi.mipicks) is already uninstalled."
    echo "GETAPPS_ALREADY_ABSENT=1"
    exit 0
  fi
  pm uninstall-system-updates com.xiaomi.mipicks >/dev/null 2>&1 || true
  res=$(pm uninstall --user 0 com.xiaomi.mipicks 2>&1)
  echo "  com.xiaomi.mipicks -> $res"
  if pm path com.xiaomi.mipicks >/dev/null 2>&1; then
    msg "ERROR: No se pudo eliminar com.xiaomi.mipicks." \
        "ERROR: Failed to remove com.xiaomi.mipicks."
    exit 1
  fi
  echo "GETAPPS_REMOVED_OK=1"
  exit 0
fi

if [ "$ONLY_ADB_USB_SEC" = "1" ]; then
  msg "=== ACTIVANDO INSTALAR VIA USB Y DEPURACION USB (AJUSTES DE SEGURIDAD) ===" \
      "=== ENABLING INSTALL VIA USB & USB DEBUGGING (SECURITY SETTINGS) ==="
  setprop persist.security.adbinstall 1
  setprop persist.security.adbinput 1
  settings put secure security_adb_install_enable 1
  v1=$(getprop persist.security.adbinstall)
  v2=$(getprop persist.security.adbinput)
  v3=$(settings get secure security_adb_install_enable 2>/dev/null)
  echo "  persist.security.adbinstall=$v1"
  echo "  persist.security.adbinput=$v2"
  echo "  secure.security_adb_install_enable=$v3"
  if [ "$v1" != "1" ] || [ "$v2" != "1" ] || [ "$v3" != "1" ]; then
    msg "ERROR: No se pudieron confirmar los 3 ajustes en 1." \
        "ERROR: Failed to verify all 3 settings as 1."
    exit 1
  fi
  echo "ADB_USB_SECURITY_OK=1"
  exit 0
fi

if [ "$ONLY_REMOVE_MIUI_INST" = "1" ]; then
  msg "=== ELIMINANDO INSTALADOR DUPLICADO DE XIAOMI (com.miui.global.packageinstaller) ===" \
      "=== REMOVING DUPLICATE XIAOMI INSTALLER (com.miui.global.packageinstaller) ==="
  ginst=$(pm path com.google.android.packageinstaller 2>/dev/null)
  if [ -z "$ginst" ]; then
    msg "ERROR: No se detecto com.google.android.packageinstaller (NewUI Package Installer V3). Abortando para no dejarte sin instalador de APKs." \
        "ERROR: com.google.android.packageinstaller (NewUI Package Installer V3) not found. Aborting to avoid leaving you without an APK installer."
    exit 1
  fi
  echo "  OK: com.google.android.packageinstaller -> $ginst"
  if ! pm path com.miui.global.packageinstaller >/dev/null 2>&1; then
    msg "El instalador duplicado com.miui.global.packageinstaller ya no esta instalado." \
        "Duplicate installer com.miui.global.packageinstaller is already absent."
    echo "MIUI_INSTALLER_ALREADY_ABSENT=1"
    exit 0
  fi
  pm uninstall-system-updates com.miui.global.packageinstaller >/dev/null 2>&1 || true
  res=$(pm uninstall --user 0 com.miui.global.packageinstaller 2>&1)
  echo "  com.miui.global.packageinstaller -> $res"
  if pm path com.miui.global.packageinstaller >/dev/null 2>&1; then
    msg "ERROR: No se pudo eliminar com.miui.global.packageinstaller." \
        "ERROR: Failed to remove com.miui.global.packageinstaller."
    exit 1
  fi
  echo "MIUI_INSTALLER_REMOVED_OK=1"
  exit 0
fi

# === LIMPIEZA EXTRA AVANZADA (GRUPO 1, GRUPO 2A ANTIVIRUS, GRUPO 2B XMSF, REVERSION TOTAL) ===
G1_SECCENTER_CMPS="
com.miui.securitycenter/com.facebook.ads.AudienceNetworkContentProvider
com.miui.securitycenter/com.yandex.mobile.ads.core.initializer.MobileAdsInitializeProvider
com.miui.securitycenter/io.appmetrica.analytics.internal.PreloadInfoContentProvider
com.miui.securitycenter/com.xiaomi.miglobaladsdk.SdkInitProvider
com.miui.securitycenter/.SystemAdContentProvider
com.miui.securitycenter/com.miui.monthreport.MonthReportProvider
com.miui.securitycenter/.cloudbackup.SettingsCloudBackupService
"

AV_SECCENTER_CMPS="
com.miui.securitycenter/com.miui.antivirus.service.GuardService
com.miui.securitycenter/com.miui.antivirus.service.DialogService
com.miui.securitycenter/com.miui.antivirus.receiver.UpdaterReceiver
com.miui.securitycenter/com.miui.antivirus.service.VirusAutoUpdateJobService
com.miui.securitycenter/com.miui.antivirus.service.VirusScanJobService
"

XMSF_SECCENTER_CMPS="
com.miui.securitycenter/com.xiaomi.push.service.receivers.PingReceiver
com.miui.securitycenter/com.miui.push.service.SecFirebaseMessagingService
"

EXTRA_GUARD="/data/adb/service.d/hos4_extra_clean_persist.sh"
EXTRA_G1_MARK="/data/adb/.hos4_extra_g1"
EXTRA_ARCORE_MARK="/data/adb/.hos4_disable_arcore"
ADSERVICES_TRUE_KEYS="global_kill_switch adid_kill_switch topics_kill_switch measurement_kill_switch fledge_select_ads_kill_switch fledge_custom_audience_service_kill_switch background_jobs_logging_kill_switch"
G2C_OPT_PKGS="com.google.android.setupwizard com.miui.vsimcore com.google.android.healthconnect.controller com.google.android.health.connect.backuprestore com.google.android.tts com.google.ar.core"

install_extra_guard() {
  mkdir -p /data/adb/service.d
  cat << EXTRAPERSISTEOF > /data/adb/service.d/hos4_extra_clean_persist.sh
#!/system/bin/sh
# Guardian persistente de Limpieza Extra (Grupo 1 + telemetria/daemons MTK + AdServices + ARCore) para HyperOS 4 (rodin).
# Cero montajes extra en /proc/mounts (compatible con SUSFS; reversible con E -> 8 o script 02).
i=0
while [ "\$(getprop sys.boot_completed)" != "1" ] && [ "\$i" -lt 60 ]; do
  sleep 2
  i=\$((i + 1))
done
sleep 8
if [ -f /data/adb/.hos4_extra_g1 ]; then
  settings put global personalized_ad_enabled 0 >/dev/null 2>&1 || true
  settings put global upload_apk_enable 0 >/dev/null 2>&1 || true
  settings delete global ad_aaid >/dev/null 2>&1 || true
  settings put global activity_starts_logging_enabled 0 >/dev/null 2>&1 || true
  setprop persist.vendor.connsys.coredump.mode 0 >/dev/null 2>&1 || true
  setprop vendor.mtklog.enabled.mobile_log_d 0 >/dev/null 2>&1 || true
  for svc in bt_dump wifi_dump emdlogger charge_logger mobile_log_d vendor.mbrain-default; do
    stop "\$svc" >/dev/null 2>&1 || true
  done
  device_config set_sync_disabled_for_tests persistent >/dev/null 2>&1 || true
  for k in global_kill_switch adid_kill_switch topics_kill_switch measurement_kill_switch fledge_select_ads_kill_switch fledge_custom_audience_service_kill_switch background_jobs_logging_kill_switch; do
    device_config put adservices "\$k" true >/dev/null 2>&1 || true
  done
  device_config put adservices adservice_enabled false >/dev/null 2>&1 || true
fi
if [ -f /data/adb/.hos4_disable_arcore ]; then
  if pm list packages -e --user 0 2>/dev/null | grep -q "^package:com\.google\.ar\.core\$"; then
    am force-stop com.google.ar.core >/dev/null 2>&1 || true
    pm disable-user --user 0 com.google.ar.core >/dev/null 2>&1 || true
  fi
fi
exit 0
EXTRAPERSISTEOF
  chmod 0755 "$EXTRA_GUARD"
  chown root:root "$EXTRA_GUARD" 2>/dev/null || true
  msg "  OK: Guardian persistente actualizado en $EXTRA_GUARD" \
      "  OK: Persistence guard updated at $EXTRA_GUARD"
}

apply_extra_g1() {
  msg "--- [GRUPO 1] Flags ads/APK/AAID, AdServices, MIS, 6 daemons y 7 providers SecurityCenter ---" \
      "--- [GROUP 1] Ad/APK/AAID flags, AdServices, MIS, 6 diagnostic daemons & 7 SecurityCenter providers ---"

  settings put global personalized_ad_enabled 0
  settings put global upload_apk_enable 0
  settings delete global ad_aaid >/dev/null 2>&1 || true
  settings put global activity_starts_logging_enabled 0
  echo "  OK: personalized_ad_enabled=0 | upload_apk_enable=0 | ad_aaid=deleted | activity_starts_logging_enabled=0"

  if pm path com.xiaomi.mis >/dev/null 2>&1; then
    res=$(pm uninstall --user 0 com.xiaomi.mis 2>&1)
    echo "  com.xiaomi.mis -> $res"
  else
    echo "  com.xiaomi.mis -> already absent"
  fi

  setprop persist.vendor.connsys.coredump.mode 0
  setprop vendor.mtklog.enabled.mobile_log_d 0
  for svc in bt_dump wifi_dump emdlogger charge_logger mobile_log_d vendor.mbrain-default; do
    stop "$svc" 2>/dev/null || true
    echo "  STOPPED: $svc -> $(getprop init.svc.$svc)"
  done

  device_config set_sync_disabled_for_tests persistent >/dev/null 2>&1 || true
  ad_ok=0
  for k in $ADSERVICES_TRUE_KEYS; do
    if device_config put adservices "$k" true >/dev/null 2>&1; then
      ad_ok=$((ad_ok+1))
    fi
  done
  if device_config put adservices adservice_enabled false >/dev/null 2>&1; then
    ad_ok=$((ad_ok+1))
  fi
  echo "  ADSERVICES_KILL_SWITCHES_OK=$ad_ok/8 | sync=$(device_config get_sync_disabled_for_tests 2>/dev/null)"

  if pm path com.miui.securitycenter >/dev/null 2>&1; then
    c_ok=0; c_skip=0
    for cmp in $G1_SECCENTER_CMPS; do
      [ -n "$cmp" ] || continue
      if pm disable "$cmp" >/dev/null 2>&1; then
        c_ok=$((c_ok+1))
        echo "  DISABLED: $cmp"
      else
        c_skip=$((c_skip+1))
        echo "  SKIP: $cmp"
      fi
    done
    echo "  G1_PROVIDERS_OK=$c_ok G1_PROVIDERS_SKIP=$c_skip"
  else
    echo "  SKIP: com.miui.securitycenter not found"
  fi

  mkdir -p /data/adb
  : > "$EXTRA_G1_MARK"
  install_extra_guard
  echo "EXTRA_G1_OK=1"
}

apply_extra_av() {
  msg "--- [GRUPO 2A] Pareja Antivirus Xiaomi (GuardService -> GuardProvider, sin bucles) ---" \
      "--- [GROUP 2A] Xiaomi Antivirus Pair (GuardService -> GuardProvider, no retry loops) ---"

  settings put global upload_apk_enable 0
  echo "  OK: global.upload_apk_enable=0"

  if pm path com.miui.securitycenter >/dev/null 2>&1; then
    for cmp in $AV_SECCENTER_CMPS; do
      [ -n "$cmp" ] || continue
      if pm disable "$cmp" >/dev/null 2>&1; then
        echo "  DISABLED: $cmp"
      else
        echo "  SKIP: $cmp"
      fi
    done
    cmd jobscheduler cancel -u 0 com.miui.securitycenter 99 >/dev/null 2>&1 || true
    cmd jobscheduler cancel -u 0 com.miui.securitycenter 210620 >/dev/null 2>&1 || true
  fi

  if pm path com.miui.guardprovider >/dev/null 2>&1; then
    res=$(pm disable-user --user 0 com.miui.guardprovider 2>&1)
    am force-stop com.miui.guardprovider 2>/dev/null || true
    echo "  com.miui.guardprovider -> $res"
  else
    echo "  com.miui.guardprovider -> already absent"
  fi
  echo "EXTRA_AV_OK=1"
}

apply_extra_xmsf() {
  msg "--- [GRUPO 2B] Pareja Mi Push (XMSFKeeper -> XMSF -> Receivers SecurityCenter) ---" \
      "--- [GROUP 2B] Mi Push Pair (XMSFKeeper -> XMSF -> SecurityCenter Receivers) ---"

  # 1. Desinstalar (user 0) PRIMERO xmsfkeeper: tiene android:persistent="true", asi que
  #    con disable-user Android igual levanta el cascaron *PERS* (~134 MB RAM) al reiniciar.
  #    Reversible al 100% con cmd package install-existing --user 0 com.xiaomi.xmsfkeeper.
  if pm path com.xiaomi.xmsfkeeper >/dev/null 2>&1; then
    res=$(pm uninstall --user 0 com.xiaomi.xmsfkeeper 2>&1)
    echo "  [1] com.xiaomi.xmsfkeeper -> $res"
  else
    echo "  [1] com.xiaomi.xmsfkeeper -> already absent"
  fi

  # 2. Luego deshabilitar xmsf y detener su proceso activo
  if pm path com.xiaomi.xmsf >/dev/null 2>&1; then
    res=$(pm disable-user --user 0 com.xiaomi.xmsf 2>&1)
    am force-stop com.xiaomi.xmsf 2>/dev/null || true
    echo "  [2] com.xiaomi.xmsf -> $res"
  else
    echo "  [2] com.xiaomi.xmsf -> already absent"
  fi

  # 3. Receivers push en SecurityCenter
  if pm path com.miui.securitycenter >/dev/null 2>&1; then
    for cmp in $XMSF_SECCENTER_CMPS; do
      [ -n "$cmp" ] || continue
      if pm disable "$cmp" >/dev/null 2>&1; then
        echo "  [3] DISABLED: $cmp"
      else
        echo "  [3] SKIP: $cmp"
      fi
    done
  fi
  msg "  NOTA: Google FCM (WhatsApp, Telegram, Gmail, Play Store) permanece 100% activo." \
      "  NOTE: Google FCM (WhatsApp, Telegram, Gmail, Play Store) remains 100% active."
  echo "EXTRA_XMSF_OK=1"
}

apply_extra_opt_apps() {
  msg "--- [GRUPO 2C] 6 apps opcionales deshabilitadas + bloqueo persistente ARCore ---" \
      "--- [GROUP 2C] 6 optional apps disabled + persistent ARCore anti-reinstall guard ---"

  for pkg in $G2C_OPT_PKGS; do
    if pm path "$pkg" >/dev/null 2>&1; then
      if [ "$pkg" = "com.google.ar.core" ]; then
        pm clear com.google.ar.core >/dev/null 2>&1 || true
      fi
      am force-stop "$pkg" 2>/dev/null || true
      res=$(pm disable-user --user 0 "$pkg" 2>&1)
      echo "  $pkg -> $res"
    else
      echo "  $pkg -> already absent"
    fi
  done

  msg "  NOTA: com.google.ar.core se DESHABILITA (no se desinstala) para evitar reinstalacion automatica desde Play Store." \
      "  NOTE: com.google.ar.core is DISABLED (not uninstalled) so Play Store will not auto-reinstall it."
  msg "  NOTA: Google App (googlequicksearchbox) y Gemini (bard) permanecen intactos." \
      "  NOTE: Google App (googlequicksearchbox) and Gemini (bard) remain untouched."

  mkdir -p /data/adb
  : > "$EXTRA_ARCORE_MARK"
  install_extra_guard
  echo "EXTRA_OPT_APPS_OK=1"
}

apply_private_dns() {
  msg "--- [DNS PRIVADO] Configurando DNS Privado DoT: $PRIVATE_DNS_HOST ---" \
      "--- [PRIVATE DNS] Configuring DoT Private DNS: $PRIVATE_DNS_HOST ---"

  case "$PRIVATE_DNS_HOST" in
    opportunistic|auto|stock)
      settings put global private_dns_mode opportunistic
      settings delete global private_dns_specifier >/dev/null 2>&1 || true
      ;;
    off)
      settings put global private_dns_mode off
      settings delete global private_dns_specifier >/dev/null 2>&1 || true
      ;;
    *)
      settings put global private_dns_mode hostname
      settings put global private_dns_specifier "$PRIVATE_DNS_HOST"
      ;;
  esac
  echo "  private_dns_mode=$(settings get global private_dns_mode 2>/dev/null)"
  echo "  private_dns_specifier=$(settings get global private_dns_specifier 2>/dev/null)"
  echo "PRIVATE_DNS_OK=1"
}

revert_extra_all() {
  msg "--- [REVERTIR] Restaurando TODA la Limpieza Extra en orden inverso seguro ---" \
      "--- [REVERT] Restoring ALL Extra Clean changes in safe reverse order ---"

  rm -f "$EXTRA_GUARD" "$EXTRA_G1_MARK" "$EXTRA_ARCORE_MARK" 2>/dev/null || true
  echo "  OK: $EXTRA_GUARD and marker files removed"

  setprop persist.vendor.connsys.coredump.mode 1
  setprop vendor.mtklog.enabled.mobile_log_d 1
  settings put global personalized_ad_enabled 2
  settings put global upload_apk_enable 1
  settings put global activity_starts_logging_enabled 1
  echo "  OK: connsys_dump=1 | mobile_log_d=1 | ads=2 | upload_apk=1 | activity_starts_logging=1"

  device_config set_sync_disabled_for_tests none >/dev/null 2>&1 || true
  for k in $ADSERVICES_TRUE_KEYS adservice_enabled; do
    device_config delete adservices "$k" >/dev/null 2>&1 || true
  done
  echo "  OK: AdServices device_config overrides deleted | sync=none"

  cmd package install-existing --user 0 com.xiaomi.mis >/dev/null 2>&1 || true
  pm enable com.xiaomi.mis >/dev/null 2>&1 || true
  echo "  OK: com.xiaomi.mis restored"

  # Grupo 1 providers
  if pm path com.miui.securitycenter >/dev/null 2>&1; then
    for cmp in $G1_SECCENTER_CMPS; do
      [ -n "$cmp" ] || continue
      pm enable "$cmp" >/dev/null 2>&1 || true
    done
    echo "  OK: 7 SecurityCenter ad/cloud providers re-enabled"
  fi

  # Grupo 2A en orden inverso: primero guardprovider, luego servicios antivirus de SecurityCenter
  if pm path com.miui.guardprovider >/dev/null 2>&1; then
    pm enable com.miui.guardprovider >/dev/null 2>&1 || true
    echo "  OK: com.miui.guardprovider re-enabled"
  fi
  if pm path com.miui.securitycenter >/dev/null 2>&1; then
    for cmp in $AV_SECCENTER_CMPS; do
      [ -n "$cmp" ] || continue
      pm enable "$cmp" >/dev/null 2>&1 || true
    done
    echo "  OK: SecurityCenter antivirus services re-enabled"
  fi

  # Grupo 2B en orden inverso: primero xmsf + receivers, luego xmsfkeeper
  if pm path com.xiaomi.xmsf >/dev/null 2>&1; then
    pm enable com.xiaomi.xmsf >/dev/null 2>&1 || true
    echo "  OK: com.xiaomi.xmsf re-enabled"
  fi
  if pm path com.miui.securitycenter >/dev/null 2>&1; then
    for cmp in $XMSF_SECCENTER_CMPS; do
      [ -n "$cmp" ] || continue
      pm enable "$cmp" >/dev/null 2>&1 || true
    done
    echo "  OK: SecurityCenter push receivers re-enabled"
  fi
  cmd package install-existing --user 0 com.xiaomi.xmsfkeeper >/dev/null 2>&1 || true
  pm enable com.xiaomi.xmsfkeeper >/dev/null 2>&1 || true
  echo "  OK: com.xiaomi.xmsfkeeper restored"

  # Grupo 2C: rehabilitar las 6 apps opcionales
  for pkg in $G2C_OPT_PKGS; do
    if pm path "$pkg" >/dev/null 2>&1; then
      pm enable "$pkg" >/dev/null 2>&1 || true
      echo "  OK: $pkg re-enabled"
    fi
  done

  # DNS Privado: solo revertir automaticamente si estaba en dns.adguard-dns.com
  cur_dns_mode=$(settings get global private_dns_mode 2>/dev/null)
  cur_dns_host=$(settings get global private_dns_specifier 2>/dev/null)
  if [ "$cur_dns_mode" = "hostname" ] && [ "$cur_dns_host" = "dns.adguard-dns.com" ]; then
    settings put global private_dns_mode opportunistic
    settings delete global private_dns_specifier >/dev/null 2>&1 || true
    echo "  OK: Private DNS restored to opportunistic (removed dns.adguard-dns.com)"
  elif [ "$cur_dns_mode" = "hostname" ]; then
    msg "  NOTA: DNS Privado personalizado ($cur_dns_host) conservado; usa E -> 6 para restaurarlo si deseas." \
        "  NOTE: Custom Private DNS ($cur_dns_host) kept untouched; use E -> 6 to reset it if desired."
  fi
  echo "EXTRA_REVERT_OK=1"
}

if [ "$ONLY_EXTRA_G1" = "1" ]; then
  apply_extra_g1
  exit 0
fi
if [ "$ONLY_EXTRA_AV" = "1" ]; then
  apply_extra_av
  exit 0
fi
if [ "$ONLY_EXTRA_XMSF" = "1" ]; then
  apply_extra_xmsf
  exit 0
fi
if [ "$ONLY_EXTRA_OPT" = "1" ]; then
  apply_extra_opt_apps
  exit 0
fi
if [ "$ONLY_PRIVATE_DNS" = "1" ]; then
  apply_private_dns
  exit 0
fi
if [ "$ONLY_EXTRA_ALL" = "1" ]; then
  apply_extra_g1
  apply_extra_av
  apply_extra_xmsf
  apply_extra_opt_apps
  exit 0
fi
if [ "$ONLY_REVERT_EXTRA" = "1" ]; then
  revert_extra_all
  exit 0
fi

if [ "$ONLY_ART" = "0" ]; then
  msg "=== 1. REVOCACIONES PREVIAS, PRIVACIDAD GLOBAL Y BLOQUEO OTA ===" \
      "=== 1. PRIVACY REVOCATIONS, GLOBAL TELEMETRY & OTA BLOCKING ==="
  settings put secure privacy_status_com.miui.msa.global 0
  settings put secure upload_log_pref 0
  settings put secure upload_debug_log_pref 0
  settings put global multi_cb 0
  settings put global send_action_app_error 0
  settings put global wifi_scan_always_enabled 0
  settings put global ble_scan_always_enabled 0
  settings put secure miui_updater_enable 0
  settings put global ota_disable_automatic_update 1

  run_data() {
    label="$1"; shift
    ok=0; fail=0
    for pkg in "$@"; do
      res=$(pm uninstall "$pkg" 2>&1)
      if echo "$res" | grep -q "Success"; then
        ok=$((ok+1))
      else
        res2=$(pm uninstall --user 0 "$pkg" 2>&1)
        if echo "$res2" | grep -q "Success"; then ok=$((ok+1)); else fail=$((fail+1)); echo "  SKIP/FAIL: $pkg"; fi
      fi
    done
    echo "${label}_OK=$ok ${label}_FAIL=$fail"
  }

  run_sys() {
    label="$1"; shift
    ok=0; fail=0
    for pkg in "$@"; do
      res=$(pm uninstall --user 0 "$pkg" 2>&1)
      if echo "$res" | grep -q "Success"; then ok=$((ok+1)); else fail=$((fail+1)); echo "  SKIP/FAIL: $pkg"; fi
    done
    echo "${label}_OK=$ok ${label}_FAIL=$fail"
  }

  msg "=== 2. APPS PREINSTALADAS EN /cust Y /product/data-app/ (31 apps) ===" \
      "=== 2. PREINSTALLED APPS IN /cust & /product/data-app/ (31 apps) ==="
  run_data "DATA_BLOAT" \
    com.block.juggle com.block.puzzle.game.hippo.mi com.jewelsblast.ivygames.Adventure.free \
    com.logame.eliminateintruder3d com.mintgames.triplecrush.tile.fun com.mintgames.wordtrip \
    com.nf.snake com.ordinaryjoy.woodblast com.sukhavati.gotoplaying.bubble.BubbleShooter.mint \
    cn.wps.moffice_eng cn.wps.xiaomi.abroad.lite com.booking com.einnovation.temu \
    com.linkedin.android com.netflix.mediaclient com.spotify.music \
    com.facebook.katana com.zhiliaoapp.musically \
    com.mi.global.pocobbs com.mi.global.shop com.miui.android.fashiongallery \
    com.miui.huanji com.xiaomi.smarthome com.duokan.phone.remotecontroller \
    com.miui.compass com.miui.notes com.miui.weather2 com.xiaomi.midrop com.xiaomi.scanner \
    com.google.android.apps.magazines com.miui.virtualsim

  msg "=== 3. PAQUETES DE SISTEMA BASE, TELEMETRIA Y APPS OPCIONALES (89 sistema) ===" \
      "=== 3. BASE SYSTEM PACKAGES, TELEMETRY & OPTIONAL APPS (89 system) ==="
  run_sys "SYS_BLOAT" \
    com.miui.msa.global com.miui.analytics com.miui.misightservice com.miui.audiomonitor com.miui.bugreport \
    com.miui.miservice com.miui.thirdappassistant com.bsp.catchlog com.debug.loggerui \
    com.android.traceur com.android.devicediagnostics com.wdstechnology.android.kryten \
    android.autoinstalls.config.Xiaomi.model com.mediatek.lbs.em2.ui com.mediatek.mdmconfig \
    com.mediatek.mdmlsample com.mediatek.atmwifimeta com.jiiov.fingerprint_factorytest \
    com.android.updater com.xiaomi.discover com.mi.appfinder \
    com.mi.globalminusscreen com.mi.globalbrowser com.mi.healthglobal com.miui.cleaner \
    com.miui.phrase com.miui.player com.miui.videoplayer com.miui.touchassistant \
    com.miui.yellowpage com.xiaomi.barrage com.xiaomi.glgm com.tencent.soter.soterserver \
    org.ifaa.aidl.manager com.miui.backup com.miui.cloudbackup com.miui.cloudservice \
    com.miui.micloudsync com.xiaomi.micloud.sdk com.xiaomi.simactivate.service \
    com.facebook.system com.facebook.appmanager com.facebook.services \
    com.microsoft.appmanager com.microsoft.deviceintegrationservice com.microsoftsdk.crossdeviceservicebroker \
    com.xiaomi.mi_connect_service com.milink.service com.xiaomi.continuity.sdkapp \
    com.xiaomi.mirror com.miui.autoui.ext com.miui.mishare.connectivity \
    com.xiaomi.aiservice com.xiaomi.aiasst.vision com.xiaomi.aon com.xiaomi.aicr \
    com.android.bips com.android.printspooler com.google.android.printservice.recommendation \
    com.android.dreams.basic com.android.dreams.phototable com.android.egg \
    com.android.bookmarkprovider com.android.providers.partnerbookmarks \
    com.google.android.marvin.talkback com.google.android.accessibility.switchaccess \
    com.google.android.adservices.api com.google.mainline.adservices com.google.mainline.telemetry \
    com.google.android.feedback com.google.android.gms.location.history com.google.android.partnersetup \
    com.google.android.apps.restore com.google.android.apps.wellbeing com.google.android.apps.safetyhub \
    com.google.ambient.streaming com.android.hotwordenrollment.okgoogle com.android.hotwordenrollment.xgoogle \
    com.android.chrome com.google.android.youtube com.google.android.apps.youtube.music \
    com.google.android.apps.photos com.google.android.gm com.google.android.apps.maps \
    com.google.android.apps.docs com.google.android.apps.subscriptions.red \
    com.google.android.apps.tachyon com.google.android.videos com.google.android.projection.gearhead

  if [ "$DO_REMOVE_GETAPPS" = "1" ]; then
    msg "=== 3B. ELIMINANDO GETAPPS (CONFIRMACION EXPLICITA) ===" \
        "=== 3B. REMOVING GETAPPS (EXPLICIT CONFIRMATION) ==="
    run_sys "GETAPPS" com.xiaomi.mipicks
  else
    msg "=== 3B. GETAPPS (com.xiaomi.mipicks) CONSERVADO PARA ACTUALIZAR APPS DEL SISTEMA ===" \
        "=== 3B. GETAPPS (com.xiaomi.mipicks) KEPT FOR SYSTEM APP UPDATES ==="
  fi

  if [ "$DO_EXTRA_HOS4" = "1" ]; then
    msg "=== 4. PAQUETES ESPECIFICOS DE HYPEROS 4 GLOBAL / EEA / ANDROID 17 (9 sistema) ===" \
        "=== 4. HYPEROS 4 GLOBAL / EEA / ANDROID 17 SPECIFIC PACKAGES (9 system) ==="
    run_sys "HOS4_EEA_EXTRA" \
      com.google.android.federatedcompute com.google.android.ondevicepersonalization.services \
      com.google.android.aicore com.google.android.apps.setupwizard.searchselector \
      com.mediatek.ygps com.xiaomi.cameratools com.google.android.calendar \
      com.google.android.as com.google.android.as.oss
  fi

  msg "=== 5. DESHABILITANDO 2 SERVICIOS MTK DE VOZ ===" \
      "=== 5. DISABLING 2 MEDIATEK VOICE SERVICES ==="
  for p in com.mediatek.voicecommand com.mediatek.voiceunlock; do
    pm disable-user --user 0 "$p" 2>&1
  done

  msg "=== 6. AJUSTES PERSISTENTES DE SISTEMA, TELEMETRIA NATIVA, 5G Y BLOQUEO PAI (KERNEL Y RAM/ZRAM 100% STOCK) ===" \
      "=== 6. PERSISTENT SYSTEM, NATIVE TELEMETRY, 5G & PAI GUARD TWEAKS (KERNEL & RAM/ZRAM 100% STOCK) ==="
  setprop persist.traced.enable 0
  stop traced 2>/dev/null || true
  stop traced_probes 2>/dev/null || true
  setprop persist.sys.misight.detectswtich 0
  setprop persist.sys.misight.ue_mode off
  stop misight 2>/dev/null || true
  settings put system power_center_5g_save_mode 0

  # Bloqueo persistente de Play Auto Installs (PAI): quita update v1001 en /data/app si Play Store lo bajo
  # e instala un guardian ligero en /data/adb/service.d/ (cero montajes en /proc/mounts, reversible con script 02)
  PAI_PKG="android.autoinstalls.config.Xiaomi.model"
  settings put secure pai_selection_page_complete 1
  pm uninstall-system-updates "$PAI_PKG" >/dev/null 2>&1 || true
  pm uninstall --user 0 "$PAI_PKG" >/dev/null 2>&1 || true
  rm -f /data/miui/pai/pre_install.appsflyer 2>/dev/null || true

  mkdir -p /data/adb/service.d
  cat << PAIEOF > /data/adb/service.d/block_pai_hos4.sh
#!/system/bin/sh
# Evita que Google Play Store reactive Play Auto Installs (PAI) tras iniciar sesion,
# detiene el daemon nativo misight en cada arranque y mantiene send_action_app_error=0.
# Cero montajes extra en /proc/mounts (compatible con SUSFS; reversible via script 02).
PAI_PKG="android.autoinstalls.config.Xiaomi.model"
i=0
while [ "\$(getprop sys.boot_completed)" != "1" ] && [ "\$i" -lt 60 ]; do
  sleep 2
  i=\$((i + 1))
done
sleep 5
settings put secure pai_selection_page_complete 1 >/dev/null 2>&1 || true
settings put global send_action_app_error 0 >/dev/null 2>&1 || true
setprop persist.sys.misight.detectswtich 0 >/dev/null 2>&1 || true
setprop persist.sys.misight.ue_mode off >/dev/null 2>&1 || true
stop misight >/dev/null 2>&1 || true
if pm path "\$PAI_PKG" >/dev/null 2>&1; then
  pm uninstall-system-updates "\$PAI_PKG" >/dev/null 2>&1 || true
  pm uninstall --user 0 "\$PAI_PKG" >/dev/null 2>&1 || true
fi
rm -f /data/miui/pai/pre_install.appsflyer 2>/dev/null || true
exit 0
PAIEOF
  chmod 0755 /data/adb/service.d/block_pai_hos4.sh
  chown root:root /data/adb/service.d/block_pai_hos4.sh 2>/dev/null || true
  msg "  OK: PAI limpiado y guardian /data/adb/service.d/block_pai_hos4.sh activo." \
      "  OK: PAI cleaned and /data/adb/service.d/block_pai_hos4.sh guard enabled."
fi

if [ "$DO_ART" = "1" ]; then
  msg "=== 7. COMPILANDO AOT (speed) APPS CLAVE DE INTERFAZ, UTILIDADES Y MODULOS PRESENTES ===" \
      "=== 7. AOT (speed) COMPILING CORE UI, UTILITIES & MODULE APPS PRESENT ==="
  CORE_CANDIDATES="com.mi.android.globallauncher com.miui.home miui.systemui.plugin com.android.systemui com.android.settings com.miui.securitycenter com.miui.securityadd com.google.android.packageinstaller com.miui.gallery com.hyper.gallery.plugin com.miui.mediaeditor com.android.camera com.android.contacts com.android.incallui com.android.mms com.google.android.dialer com.google.android.apps.messaging com.google.android.contacts com.miui.miwallpaper com.mi.android.globalFileexplorer com.google.android.inputmethod.latin com.xiaomi.calendar com.android.deskclock com.miui.calculator com.miui.screenrecorder com.android.soundrecorder eu.xiaomi.ext com.miui.home.kashi.ext"
  CORE_PRESENT=""
  total=0; skip=0
  for pkg in $CORE_CANDIDATES; do
    if pm path "$pkg" >/dev/null 2>&1; then
      CORE_PRESENT="$CORE_PRESENT $pkg"
      total=$((total+1))
    else
      skip=$((skip+1))
    fi
  done
  ok=0; fail=0; idx=0
  for pkg in $CORE_PRESENT; do
    idx=$((idx+1))
    res=$(cmd package compile -m speed -f "$pkg" 2>&1)
    if echo "$res" | grep -q "Success"; then
      ok=$((ok+1))
      echo "  [$idx/$total] $pkg -> OK"
    else
      fail=$((fail+1))
      echo "  [$idx/$total] $pkg -> FAIL"
    fi
  done
  echo "AOT_CORE_OK=$ok AOT_CORE_FAIL=$fail AOT_CORE_SKIP=$skip"
fi

if [ "$DO_USER_ART" = "1" ]; then
  msg "=== 8. COMPILANDO AOT (speed) TODAS LAS APPS DE USUARIO (-3) ===" \
      "=== 8. AOT (speed) COMPILING ALL USER APPS (-3) ==="
  USER_PKGS=$(pm list packages -3 | sed "s/package://" | sort)
  utotal=$(printf "%s\n" "$USER_PKGS" | grep -c .)
  uok=0; ufail=0; uidx=0
  for pkg in $USER_PKGS; do
    [ -n "$pkg" ] || continue
    uidx=$((uidx+1))
    res=$(cmd package compile -m speed -f "$pkg" 2>&1)
    if echo "$res" | grep -q "Success"; then
      uok=$((uok+1))
      echo "  [$uidx/$utotal] $pkg -> OK"
    else
      ufail=$((ufail+1))
      echo "  [$uidx/$utotal] $pkg -> FAIL"
    fi
  done
  echo "AOT_USER_OK=$uok AOT_USER_FAIL=$ufail"
fi
'@

$remoteScript = $header + $body + "`n'`n"
$remoteScript -replace "`r", "" | & adb @adbArgs shell sh
if ($LASTEXITCODE -ne 0) {
    Write-Host (T "El script termino con errores (codigo $LASTEXITCODE). Revisa la salida anterior." "The script exited with errors (code $LASTEXITCODE). Check the output above.") -ForegroundColor Red
    exit $LASTEXITCODE
}

if ($OnlyFixRustLauncherPoco) {
    Write-Host (T "Listo. Reinicia el telefono para que HyperOS 4 Rust Launcher Mod (com.miui.home) cargue en POCO." "Done. Reboot the phone so HyperOS 4 Rust Launcher Mod (com.miui.home) loads on POCO.") -ForegroundColor Green
    Write-Host (T "Para volver a POCO Launcher en cualquier momento, desactiva o elimina hyperos_rust_launcher_mod en KernelSU Next y reinicia." "To return to POCO Launcher at any time, disable or remove hyperos_rust_launcher_mod in KernelSU Next and reboot.") -ForegroundColor Gray
} elseif ($OnlySwitchXiaomiTelephonyGlobal) {
    Write-Host (T "Listo. Telefonia nativa Xiaomi restaurada en ROM Global y apps de Google retiradas. Reinicia el equipo para consolidar el cambio." "Done. Native Xiaomi telephony restored on Global ROM and Google apps removed. Reboot the device to finalize the change.") -ForegroundColor Green
    Write-Host (T "Reversible en cualquier momento con 'cmd package install-existing' (u opcion 7 del menu) para com.google.android.dialer / apps.messaging / contacts / com.android.phone.cust.overlay.miui." "Reversible at any time via 'cmd package install-existing' (or menu option 7) for com.google.android.dialer / apps.messaging / contacts / com.android.phone.cust.overlay.miui.") -ForegroundColor Gray
} elseif ($OnlyRemoveGetApps) {
    Write-Host (T "Listo. GetApps (com.xiaomi.mipicks) eliminado sin tocar ninguna otra app ni requerir reinicio." "Done. GetApps (com.xiaomi.mipicks) removed without touching any other app or requiring a reboot.") -ForegroundColor Green
    Write-Host (T "Si necesitas restaurarlo despues: adb shell cmd package install-existing com.xiaomi.mipicks (o usa la opcion 7 del menu)." "To restore it later: adb shell cmd package install-existing com.xiaomi.mipicks (or use menu option 7).") -ForegroundColor Gray
} elseif ($OnlyEnableAdbUsbSecurity) {
    Write-Host (T "Listo. Instalar via USB y Depuracion USB (Ajustes de seguridad) activados." "Done. Install via USB & USB Debugging (Security Settings) enabled.") -ForegroundColor Green
} elseif ($OnlyRemoveMiuiInstaller) {
    Write-Host (T "Listo. Instalador duplicado de Xiaomi (com.miui.global.packageinstaller) verificado/eliminado; NewUI Package Installer V3 permanece activo." "Done. Duplicate Xiaomi installer (com.miui.global.packageinstaller) verified/removed; NewUI Package Installer V3 remains active.") -ForegroundColor Green
    Write-Host (T "Si necesitas restaurarlo despues: adb shell cmd package install-existing com.miui.global.packageinstaller (o usa la opcion 7 del menu)." "To restore it later: adb shell cmd package install-existing com.miui.global.packageinstaller (or use menu option 7).") -ForegroundColor Gray
} elseif ($OnlyExtraCleanGroup1) {
    Write-Host (T "Listo. Grupo 1 aplicado con persistencia automatica (/data/adb/service.d/hos4_extra_clean_persist.sh). Reinicia cuando quieras para comprobarlo." "Done. Group 1 applied with automatic reboot persistence (/data/adb/service.d/hos4_extra_clean_persist.sh). Reboot anytime to verify.") -ForegroundColor Green
    Write-Host (T "Reversible al 100% con opcion E -> 8 del menu (o -OnlyRevertExtraClean)." "100% reversible via menu option E -> 8 (or -OnlyRevertExtraClean).") -ForegroundColor Gray
} elseif ($OnlyExtraCleanAntivirus) {
    Write-Host (T "Listo. Pareja Antivirus (GuardService + GuardProvider) desactivada de forma persistente sin bucles de reintento." "Done. Antivirus pair (GuardService + GuardProvider) persistently disabled with zero retry loops.") -ForegroundColor Green
    Write-Host (T "Reversible al 100% con opcion E -> 8 del menu (o -OnlyRevertExtraClean)." "100% reversible via menu option E -> 8 (or -OnlyRevertExtraClean).") -ForegroundColor Gray
} elseif ($OnlyExtraCleanXmsf) {
    Write-Host (T "Listo. Pareja Mi Push (XMSFKeeper -> XMSF + receivers) desactivada de forma persistente. Google FCM sigue intacto." "Done. Mi Push pair (XMSFKeeper -> XMSF + receivers) persistently disabled. Google FCM remains intact.") -ForegroundColor Green
    Write-Host (T "Reversible al 100% con opcion E -> 8 del menu (o -OnlyRevertExtraClean)." "100% reversible via menu option E -> 8 (or -OnlyRevertExtraClean).") -ForegroundColor Gray
} elseif ($OnlyExtraCleanOptApps) {
    Write-Host (T "Listo. Grupo 2C aplicado: 6 apps opcionales deshabilitadas y guardian anti-reactivacion ARCore activo." "Done. Group 2C applied: 6 optional apps disabled and ARCore anti-reinstall guard active.") -ForegroundColor Green
    Write-Host (T "Reversible al 100% con opcion E -> 8 del menu (o -OnlyRevertExtraClean)." "100% reversible via menu option E -> 8 (or -OnlyRevertExtraClean).") -ForegroundColor Gray
} elseif ($OnlySetPrivateDns) {
    Write-Host (T "Listo. DNS Privado DoT configurado en '$dnsHostSafe'." "Done. Private DNS DoT configured to '$dnsHostSafe'.") -ForegroundColor Green
    Write-Host (T "Para restaurar a automatico stock usa: opcion E -> 6 (o -OnlySetPrivateDns -PrivateDnsHost opportunistic)." "To restore stock automatic mode use: option E -> 6 (or -OnlySetPrivateDns -PrivateDnsHost opportunistic).") -ForegroundColor Gray
} elseif ($OnlyExtraCleanAll) {
    Write-Host (T "Listo. Limpieza Extra completa (Grupo 1 + 2A + 2B + 2C) aplicada con persistencia en reinicios." "Done. Full Extra Clean (Group 1 + 2A + 2B + 2C) applied with reboot persistence.") -ForegroundColor Green
    Write-Host (T "Reversible al 100% con opcion E -> 8 del menu (o -OnlyRevertExtraClean). Reinicia para consolidar todo." "100% reversible via menu option E -> 8 (or -OnlyRevertExtraClean). Reboot to finalize.") -ForegroundColor Gray
} elseif ($OnlyRevertExtraClean) {
    Write-Host (T "Listo. Toda la Limpieza Extra revertida en orden inverso seguro. Reinicia el equipo para restaurar los daemons stock." "Done. All Extra Clean changes reverted in safe reverse order. Reboot the device to restore stock daemons.") -ForegroundColor Green
} elseif ($OnlyArtCompile) {
    Write-Host (T "Listo. Compilacion ART speed completada (no se modificaron ni desinstalaron apps; no requiere reinicio)." "Done. ART speed compilation completed (no apps were modified or uninstalled; no reboot required).") -ForegroundColor Green
} else {
    Write-Host (T "Listo. Reinicia el equipo para aplicar por completo la limpieza y los ajustes." "Done. Reboot the device to fully apply debloat and tweaks.") -ForegroundColor Green
}
