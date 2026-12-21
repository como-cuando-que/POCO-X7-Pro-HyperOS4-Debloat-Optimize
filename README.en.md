> 🌐 [Español](README.md) | **English**

# Complete Setup, Debloat, Modules & Audit Guide — HyperOS 4 Global (`OS4.0.2.0.XOJMIXM`) / EEA (`OS4.0.1.0.XOJEUXM`) + EVONIX 4.6.1 Kernel on POCO X7 Pro (`rodin`)

**Device and test environment details where this guide was verified**

| Field | Verified Test Environment |
|---|---|
| **Device / Codename** | POCO X7 Pro (`rodin_global` / `rodin_eea` · `2412DPC0AG`) |
| **Base ROM** | **HyperOS 4 Global — `OS4.0.2.0.XOJMIXM`** & **HyperOS 4 EEA — `OS4.0.1.0.XOJEUXM`** (Android 17 · SDK 37 · Patch `2026-11-01`) |
| **Kernel / Security** | **[`6.6.144-EVONIX-HOS-V4.6.1`](https://github.com/NEESCHAL-3/EVONIX-Kernel/)** ([`EVONIX-V4.6.1-HyperOS-KSU-SUSFS-rodin.zip`](https://github.com/NEESCHAL-3/EVONIX-Kernel/releases/download/v4.6.1/EVONIX-V4.6.1-HyperOS-KSU-SUSFS-rodin.zip)) · **SELinux `Enforcing`** · `verifiedboot = green` · `flash_locked = 1` *(with hiding active; without hiding on an unlocked bootloader Android reports `orange` / `0`)* · UFS `sdc [cpq] / sda-sdb [adios]` · TCP `bbr` · CPU `schedutil` |
| **Root / KSU Modules** | **[KernelSU Next](https://github.com/KernelSU-Next/KernelSU-Next)** (`com.rifsxd.ksunext`, `v3.4.2`, `u:r:ksu:s0`) · **Active clean AOSP stack (`7` modules, no `DisableApkVerification`):** `Hybrid Mount 6.2.6`, `Zygisk Next 1.5.3`, `SUSFS v2.4.0-R28`, `HMA-OSS oss-179`, **`Sorry Google Placeholders v1.1 + Anti-PAI`**, **`OptiHyperOS v2.3`**, and **`Official Launcher v1.1`** (`8.01.03.1383`) · *Full verified catalog: **`16` modules** (`8` custom in [POCO-X7-Pro-HyperOS4-KSU-Modules](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules) + optional UI mods; pick only one launcher module)* |
| **Network / 5G & Telephony** | `ro.vendor.radio.5g = 3` (5G NSA+SA) · `preferred_network_mode = 33,33` / `32,32` · `power_center_5g_save_mode = 0` · **Private DNS DoT (`dns.adguard-dns.com`)** · **Native Xiaomi Phone, InCallUI & Messages active** with `CallRecorderService` *(restored natively via menu **option `T`** on Global `XOJMIXM` without a KSU module, or via KSU module on EEA `XOJEUXM`)* |
| **Live Verified Results** | **Global `4.0.2.0` (`v1.5` + clean `7`-module stack) & EEA `4.0.1.0`:** up to **`130` packages removed** + **`2` MTK voice services disabled**, **Group 1/2A/2B/2C** (`6` log daemons stopped, `8/8` `AdServices` kill switches `persistent`, `6` optional apps + **`ARCore` disabled** with boot guard, **PAI hidden via whiteout** in `SorryGoogle v1.1`), **`0` resurrected**, **`0` `privapp` errors**, `traced` & `misight` stopped, **`HOME = com.miui.home` (`801031383`)**, **ART `speed` verified**, **`7.57–7.88 GB` RAM available**, **ZRAM `3.72×` (`OptiHyperOS v2.3`)**, **`120.00 Hz`**, **`0` crashes**, **`0` tombstones**, **`0` ANRs**, **`0` OOM/panics**, and **`0` active wakelocks**. |

---

## 0. Exact Installation & Setup Order (Step by Step)

Follow this exact order starting from a clean install of **HyperOS 4 Global (`OS4.0.2.0.XOJMIXM`)** or **HyperOS 4 EEA (`OS4.0.1.0.XOJEUXM`)** to reproduce the setup cleanly without errors or conflicts:

> **PC Requirements:** Windows with **PowerShell** and **`ADB` / `Fastboot`** ([Android Platform-Tools](https://developer.android.com/tools/releases/platform-tools)) available in `PATH`. To install it and automatically add it to `PATH` from PowerShell, run:
> ```powershell
> winget install Google.PlatformTools
> ```
> *(Close and reopen PowerShell afterwards so the updated `PATH` takes effect. The scripts automatically verify ADB connectivity and root permission for `Shell` before applying any changes.)*

1. **Install a clean HyperOS 4 (`OS4.0.2.0.XOJMIXM` Global or `OS4.0.1.0.XOJEUXM` EEA) ROM and complete initial boot:**
   * Update from HyperOS 3 / 4 via the official updater (Mi Pilot / public OTA) or flash the official Fastboot ROM `.tgz` with Mi Flash Tool using **`clean all`** *(**NEVER** `clean all and lock`)*.
   * Once booted into HyperOS 4 (`OS4.0.2.0.XOJMIXM` or `OS4.0.1.0.XOJEUXM`), perform a **Factory Reset** from *Settings → About phone → Factory reset* (using stock Android 17 recovery) and complete the initial setup wizard to reach the home screen.
2. **Flash the [EVONIX 4.6.1 Kernel](https://github.com/NEESCHAL-3/EVONIX-Kernel/) ([`EVONIX-V4.6.1-HyperOS-KSU-SUSFS-rodin.zip`](https://github.com/NEESCHAL-3/EVONIX-Kernel/releases/download/v4.6.1/EVONIX-V4.6.1-HyperOS-KSU-SUSFS-rodin.zip)):**
   * Officially compatible with **HyperOS 4 / Android 17** keeping the Linux `6.6.144` Android GKI base (`adios`, `bbr`, `schedutil`, KernelSU Next `v3.4.2`, and SUSFS `v2.4.0`).
   * If using the AnyKernel3 `.zip` package, boot into **Fastboot** and flash the **[HyperOS 4-specific OrangeFox (Telegram)](https://t.me/RodinNepal/93841)** to `vendor_boot` *(HyperOS 4 build released by [NEESCHAL-3](https://github.com/NEESCHAL-3) on Telegram; source repository and other releases at [GitHub — OrangeFox-rodin-source](https://github.com/NEESCHAL-3/OrangeFox-rodin-source/))* using two separate commands:
     1. `fastboot flash vendor_boot <ofox_hos4>.img`
     2. `fastboot reboot` — **as soon as you run this command, press and hold Volume Up (`Vol +`)** until the OrangeFox logo appears.
   * Once inside OrangeFox, flash the EVONIX 4.6.1 `.zip` *(no Format Data or wipes)* and reboot to system.
3. **Install the [KernelSU Next](https://github.com/KernelSU-Next/KernelSU-Next) manager (`v3.4.2`):**
   * Install the APK (`com.rifsxd.ksunext`), open it, and confirm it detects the EVONIX 4.6.1 kernel properly.
4. **Enable ADB debugging on the phone:**
   * Go to *Settings → About phone* (tap *OS version* 7 times) → *Additional settings → Developer options* and enable **USB debugging**, **Install via USB**, and **USB debugging (Security settings)** *(if Xiaomi asks for a Mi Account or SIM card to toggle the last two, grant root to `Shell` in Step `5` first and then use menu **option `U`** / `-OnlyEnableAdbUsbSecurity` to enable them via root)*.
5. **Grant root access to `Shell` (ADB) in KernelSU Next:**
   * Open **KernelSU Next → Superuser**, locate **`Shell`** (`com.android.shell`, UID `2000`), and toggle superuser permission on *(without this, `adb shell su -c ...` scripts cannot run; once granted, you can run menu **option `U`** if **Install via USB** still needed enabling)*.
6. **Run the initial deep debloat, Xiaomi Telephony (Global), and Advanced Extra Clean (`E`), then reboot:**
   * Double-click **[HyperOS4_Menu.bat](HyperOS4_Menu.bat)** and choose **option `1`** *(or run `.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -SkipArtCompile`)* **before** installing your personal apps.
   * This removes `129` packages (`31` in `/cust` & `/product/data-app/` + `89` base system + `9` HOS 4-specific; the menu asks separately whether to keep or remove **GetApps** `com.xiaomi.mipicks` in case you want to update system apps like `XMSF` first), disables the `2` MTK voice services, and applies the global telemetry revocations (`privacy_status_msa`, `upload_log_pref`, `multi_cb`, `send_action_app_error`, `wifi/ble_scan_always_enabled`) + `traced = 0` + `misight = 0` + `power_center_5g_save_mode = 0` *(leaving kernel and Google telephony untouched)*.
   * *(Optional — GLOBAL `XOJMIXM` ONLY, NOT EEA)* Run **option `T`** (`-OnlySwitchXiaomiTelephonyGlobal`) to restore native Xiaomi Phone/InCallUI/Messages with call recording from `/product/priv-app/` and remove the 4 Google apps *(on EEA this is done in Step `7` via KSU module)*.
   * *(Optional, after updating system apps in GetApps)* Run **option `G`** (`-OnlyRemoveGetApps`) to remove GetApps.
   * *(Recommended — clean AOSP-style ad/telemetry-free setup)* Open **option `E`** and run **`E -> 7`** *(or selectively **`E -> 2`** through **`E -> 6`**)* to apply **extended Group 1** (`ad_aaid`, `activity_starts_logging_enabled=0`, `MIS`, `6` log daemons including `mobile_log_d` and `vendor.mbrain-default`, `8/8` Google `AdServices` kill switches in `persistent`, and `7` `SecurityCenter` providers), **Group 2A** (Antivirus pair), **Group 2B** (Mi Push pair: `XMSFKeeper` → `XMSF`), **Group 2C** (`6` optional apps + **`ARCore` disabled** with anti-reinstall boot guard, keeping Google App and Gemini untouched), and **Private DNS DoT** (`dns.adguard-dns.com`). **Reboot the device** when finished.
7. **Configure KernelSU Next and install your KSU module stack (recommended clean stack or full catalog):**
   * Follow the exact order in **[Section `2`](#2-kernelsu-next-module-stack-for-hyperos-4-clean-setup--16-module-catalog)** *(and its quick guide in **[Section `2.1`](#21-quick-guide-to-installing-modules-and-mods-on-kernelsu-next-optional)**)*.
   * **Recommended clean AOSP stack (live-verified on Global `OS4.0.2.0.XOJMIXM`, `7` modules, *no* `DisableApkVerification`):** disable **«Unmount modules by default»**, install **Hybrid Mount `6.2.6`**, `Zygisk Next 1.5.3`, `SUSFS v2.4.0-R28`, `HMA-OSS oss-179`, **`Sorry Google Placeholders v1.1 + Anti-PAI`**, **`OptiHyperOS AOSP Efficiency v2.3`**, and **`Official Launcher for POCO v1.1`** (`8.01.03.1383`).
   * **Optional extras** at **[POCO-X7-Pro-HyperOS4-KSU-Modules](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules)**: `Xiaomi Dialer/InCallUI/Messages v1.2-HOS4` *(for EEA)*, `Flagship Visual Unlock v2.0.1`, `90Hz Refresh Rate Unlock v1.0`, `5 Notification Icons v1.0`, and third-party UI mods *(which require `DisableApkVerification`)*.
8. **Manual final privacy & memory checks:**
   * In your Google account: *Settings → Google → All services → **Usage & diagnostics*** (**OFF**) and *Settings → Google → All services → **Ads → Delete advertising ID***.
   * Confirm **Memory extension** is turned off (`persist.miui.extm.enable = 0`).
9. **Install your personal apps and compile ART `speed` at the end:**
   * Once your final setup is installed, run **option `5`** in **[HyperOS4_Menu.bat](HyperOS4_Menu.bat)** *(or `.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -OnlyArtCompile -CompileUserApps`)* to compile all core + user apps to **ART `speed`** without uninstalling anything again.

> [!TIP]
> **Which system apps to update in GetApps (and which NOT to update if using KSU UI mods)?**
> * **Safe & recommended to update:** **Xiaomi Service Framework** (`com.xiaomi.xmsf` — `Mi Push` notification engine), **System service plugin** (`com.miui.securityadd` — Game Turbo, sidebar & floating windows; *not* replaced by `Modded Security Center`), and unmodded kept utilities (**Gallery**, **Gallery Editor**, **Calculator**, **Clock**, **Screen Recorder**, **Voice Recorder**, **Xiaomi Calendar**, **File Manager**, **Themes**). *(Afterwards, if you don't use GetApps daily, you can remove it via menu **option `G`** / `-OnlyRemoveGetApps`, or via `adb shell pm uninstall --user 0 com.xiaomi.mipicks`.)*
> * **Do NOT update if using the KSU UI mods (Section `2`):** **Security** (`com.miui.securitycenter` — overrides `Modded Security Center`), **System UI Plugin** (`miui.systemui.plugin` — overrides `FreeStyle Control Centre Mod`), **System / POCO Launcher** (`com.miui.home` / `com.mi.android.globallauncher` — overrides `HyperOS 4 Launcher Mod`), and **Package Installer** (`com.google.android.packageinstaller` / `com.miui.global.packageinstaller` — overrides `NewUI Package Installer V3`). If updated by mistake, revert to the module's APK via `adb shell pm uninstall-system-updates <package>`.

---

## Repository Structure

```text
POCO-X7-Pro-HyperOS4-Debloat-Optimize/
├── README.md                                             # Complete guide in Spanish
├── README.en.md                                          # This complete guide in English (step-by-step, packages, links & audit)
├── HyperOS4_Menu.bat                                     # Double-click on Windows: prompts language (ES/EN) and launches the interactive menu
└── scripts/
    ├── 00_menu_hos4_eea_evonix.ps1                       # Bilingual ES/EN interactive menu (options 1–9, T, G, U, P, D, R, L & ENTER to return)
    ├── 01_limpieza_y_optimizacion_hos4_eea_evonix.ps1    # Debloat (129 pkgs + optional GetApps) + POCO Launcher Fix + tweaks + ART speed (ES/EN)
    └── 02_revertir_optimizaciones_hos4_eea.ps1           # Reverts system (`traced`, `misight`), 5G & PAI guard tweaks (Section 3) back to stock (ES/EN)
```

> [!TIP]
> **Quick download (extract & run):** download **`POCO-X7-Pro-HyperOS4-Debloat-Optimize-Scripts_v1.5.1.zip`** from **[GitHub Releases](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-Debloat-Optimize/releases/latest)**, extract it anywhere, and double-click **`HyperOS4_Menu.bat`**.

> [!NOTE]
> This repository hosts only the guide and scripts. The **8 custom KSU modules** built for this guide (`Xiaomi Dialer/InCallUI/Messages`, `HyperOS 4 Flagship Visual Unlock`, `HyperOS 4 90Hz Refresh Rate Unlock`, `HyperOS 4 5 Notification Icons`, `HyperOS 4 Sorry Google Placeholders v1.1 + Anti-PAI`, `HyperOS 4 Official Launcher for POCO v1.1`, `HyperOS 4 Launcher Mod [POCO Fix]`, and **`HyperOS 4 OptiHyperOS AOSP Efficiency v2.3`**) are hosted in their dedicated repository **[POCO-X7-Pro-HyperOS4-KSU-Modules](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules)** (uncompressed files + changelogs in the repo and flashable `.zip` builds in **[Releases](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases)**), while all third-party binaries (kernel, root manager, and mods) are downloaded directly from their official links in Section `0` and Section `2`.

---

## 1. Deep App Debloat (`129` base + `1` optional GetApps = up to `130` removed by script + `2` disabled)

**Recommended method (bilingual ES/EN interactive menu):** double-click **[HyperOS4_Menu.bat](HyperOS4_Menu.bat)** *(it asks your preferred language at startup: `1) Español` / `2) English`; you can also run `.\scripts\00_menu_hos4_eea_evonix.ps1 -Lang en` directly in PowerShell or press `L` inside the menu to switch languages live)*. It displays live ADB & Root status, orders options following the step-by-step workflow, prompts for confirmation on destructive actions *(including a dedicated prompt to keep or remove **GetApps**)*, and returns to the main menu on `ENTER`.

Underlying CLI script: **[01_limpieza_y_optimizacion_hos4_eea_evonix.ps1](scripts/01_limpieza_y_optimizacion_hos4_eea_evonix.ps1)**

> [!WARNING]
> **Read before running the full debloat (option `1`/`2`/`3` or script `01`):**
> * Run the full debloat **only on a clean install (before restoring your personal apps)**. If you already installed apps like Facebook, TikTok, Spotify, Netflix, LinkedIn, WPS Office, Booking, or Temu, the script will uninstall them unless you remove them from the list or use option `5` (`-OnlyArtCompile`).
> * The script removes **Google Chrome** and **Mi Browser** (you will have no browser until you install your preferred one from Play Store), as well as Gmail, Maps, YouTube, Google Photos, Google News, and Google Calendar *(**native Xiaomi Calendar** `com.xiaomi.calendar` is kept)*.
> * **GetApps (`com.xiaomi.mipicks`):** **kept by default** in case you need it to update system apps; only removed after explicit confirmation in the menu, passing `-RemoveGetApps` during initial debloat, or later on its own via menu **option `G`** (`-OnlyRemoveGetApps`).
> * **Google telephony untouched by the base debloat:** the base debloat (`1`/`2`/`3`) **does NOT remove** Google Phone, Messages, or Contacts. On **HyperOS 4 Global (`MI`, e.g. `OS4.0.2.0.XOJMIXM` — GLOBAL ONLY, NOT EEA)** you can use menu **option `T`** (`-OnlySwitchXiaomiTelephonyGlobal`) to restore Xiaomi's stock `/product/priv-app/` APKs and remove the 4 Google apps without any KSU module. On **HyperOS 4 EEA (`EU`)**, use the optional module `Xiaomi_Dialer_InCallUI_Messages_HOS4_EEA.zip` (`v1.2-HOS4`, Step `7` / Section `2`).
> * **Kernel and multitasking untouched:** this script **does not modify** EVONIX kernel parameters or RAM/ZRAM/LMKD/multitasking settings.

```powershell
# Easiest method — open the interactive console menu (or double-click HyperOS4_Menu.bat):
.\scripts\00_menu_hos4_eea_evonix.ps1

# Direct CLI usage (advanced, in chronological order):
# 1. Step 6 — Initial debloat (129 apps + tweaks, keeps GetApps) WITHOUT compiling ART yet:
.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -SkipArtCompile

# 1B. Same as above, also removing GetApps (com.xiaomi.mipicks):
.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -SkipArtCompile -RemoveGetApps

# 2. Step 7 / Section 2.1 (optional, only if you installed HyperOS 4 Rust Launcher Mod on a POCO):
.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -OnlyFixRustLauncherPoco

# 2B. GLOBAL (MI) ROM ONLY (e.g. OS4.0.2.0.XOJMIXM — NOT for EEA): restore stock Xiaomi telephony & remove Google:
.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -OnlySwitchXiaomiTelephonyGlobal

# 2C. Optional (after updating XMSF/SecurityAdd/Gallery): remove GetApps only without touching anything else:
.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -OnlyRemoveGetApps

# 2D. Optional: enable "Install via USB" & "USB debugging (Security settings)" via root:
.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -OnlyEnableAdbUsbSecurity

# 2E. Optional (only if using NewUI Package Installer V3): remove duplicate Xiaomi installer:
.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -OnlyRemoveMiuiInstaller

# 2F. Optional (Advanced Extra Clean v1.5 - Groups 1, 2A/2B/2C, AdServices, ARCore & Private DNS):
.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -OnlyExtraCleanGroup1
.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -OnlyExtraCleanAntivirus
.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -OnlyExtraCleanXmsf
.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -OnlyExtraCleanOptApps
.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -OnlySetPrivateDns -PrivateDnsHost "dns.adguard-dns.com"
.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -OnlyExtraCleanAll
.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -OnlyRevertExtraClean

# 3. Step 9 (at the end, after installing all your modules and personal apps — removes NOTHING):
.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -OnlyArtCompile -CompileUserApps

# Other optional flags (combinable):
#   -RemoveGetApps                   Also removes GetApps (com.xiaomi.mipicks) during full debloat; kept by default
#   -SkipExtraHos4                   Skips the 9 extra HOS4 EEA packages (keeps AICore, Android System Intelligence, Google Calendar, etc.)
#   -SkipArtCompile                  Skips ART speed compilation of core system/UI apps
#   -CompileUserApps                 Also compiles all installed user apps (-3) to ART speed
#   -OnlyArtCompile                  Skips debloat & tweaks; runs only ART speed compilation
#   -OnlyFixRustLauncherPoco         Patches hyperos_rust_launcher_mod for POCO (system.prop + MiLauncherGlobal whiteout + FINDER_ACCESS)
#   -OnlySwitchXiaomiTelephonyGlobal Restores stock /product Xiaomi Contacts/InCallUI/Messages & removes Google (GLOBAL MI ROM ONLY, NOT EEA)
#   -OnlyRemoveGetApps               Removes GetApps (com.xiaomi.mipicks) only without uninstalling anything else (menu option G)
#   -OnlyEnableAdbUsbSecurity        Enables Install via USB & USB Debugging (Security Settings) via root (menu option U)
#   -OnlyRemoveMiuiInstaller         Removes com.miui.global.packageinstaller after confirming NewUI Package Installer V3 is active (option P)
#   -OnlyExtraCleanGroup1            Extended Group 1: ad/APK/AAID flags, AdServices (8/8), MIS, 6 log daemons & 7 providers (menu E -> 2)
#   -OnlyExtraCleanAntivirus         Group 2A: disables 5 AV components (incl. 2 JobServices) + GuardProvider together (menu E -> 3)
#   -OnlyExtraCleanXmsf              Group 2B: disables XMSFKeeper -> XMSF + push receivers; Google FCM stays intact (menu E -> 4)
#   -OnlyExtraCleanOptApps           Group 2C: disables 6 optional apps + persistent ARCore anti-reinstall guard (menu E -> 5)
#   -OnlySetPrivateDns               Configures DoT Private DNS with -PrivateDnsHost (default dns.adguard-dns.com or opportunistic) (menu E -> 6)
#   -PrivateDnsHost <host>           DoT hostname (or opportunistic/auto/stock/off) used with -OnlySetPrivateDns
#   -OnlyExtraCleanAll               Applies Group 1 + 2A + 2B + 2C with reboot persistence (menu E -> 7)
#   -OnlyRevertExtraClean            Reverts ALL Extra Clean changes in safe reverse order & removes service.d/markers (menu E -> 8)
#   -Lang <es|en>                    Console output language (es by default, en for English; supported on scripts 00, 01, and 02)
#   -Serial <id>                     Target a specific ADB device if more than one is connected
```

#### 1.1.1. Advanced Extra Clean — Menu Option `E` (`v1.5`, Persistent & Reversible)

Available in `HyperOS4_Menu.bat` as **Step 1 option `E`** (includes a submenu with a **detailed description at `E -> 1`** and **full undo at `E -> 8`**):

* **Group 1 (`-OnlyExtraCleanGroup1`, recommended, 0 retry loops):** sets `personalized_ad_enabled=0`, `upload_apk_enable=0`, deletes `global.ad_aaid`, and sets `activity_starts_logging_enabled=0`; removes `com.xiaomi.mis` (leftover Continuity/AICR service with `ChargerReceiver`); stops **`6` log/analytics daemons** (`bt_dump`, `wifi_dump` via `persist.vendor.connsys.coredump.mode=0`, `emdlogger`, `charge_logger`, **`mobile_log_d`** via `vendor.mtklog.enabled.mobile_log_d=0`, and **`vendor.mbrain-default`**); applies all **`8` Google `AdServices` / Privacy Sandbox kill switches** (`device_config set_sync_disabled_for_tests persistent`); and disables the **7 ad/analytics/cloud-backup providers** embedded in `com.miui.securitycenter` (`AudienceNetworkContentProvider`, `MobileAdsInitializeProvider`, `PreloadInfoContentProvider`, `SdkInitProvider`, `.SystemAdContentProvider`, `MonthReportProvider`, and `.cloudbackup.SettingsCloudBackupService`). **Zero `.activity.*` touched** (keeps Sidebar, Hyper Island, Game Turbo, permissions, and battery).
* **Group 2A (`-OnlyExtraCleanAntivirus`, Antivirus pair with 0 retry loops):** sets `upload_apk_enable=0`, disables all **5 antivirus components** inside `SecurityCenter` first (`GuardService`, `DialogService`, `UpdaterReceiver`, **`VirusAutoUpdateJobService`**, and **`VirusScanJobService`**, canceling pending jobs `99` and `210620`), then disables `com.miui.guardprovider` (`pm disable-user --user 0` + `am force-stop`).
* **Group 2B (`-OnlyExtraCleanXmsf`, anti-drain Mi Push pair):** uninstalls for user 0 (**`pm uninstall --user 0`**) `com.xiaomi.xmsfkeeper` **first** (because `android:persistent="true"` makes Android still spawn a ~134 MB idle process under `disable-user`), then disables `com.xiaomi.xmsf` (`+ force-stop`) and `SecurityCenter`'s push receivers (`PingReceiver`, `SecFirebaseMessagingService`). 100% reversible via `install-existing` in `E -> 8`. **Google FCM (WhatsApp, Telegram, Gmail, Play Store) stays intact.**
* **Group 2C (`-OnlyExtraCleanOptApps`, 6 optional apps + ARCore guard):** disables (`pm disable-user --user 0` + `am force-stop`) `com.google.android.setupwizard`, `com.miui.vsimcore`, `com.google.android.healthconnect.controller`, `com.google.android.health.connect.backuprestore`, `com.google.android.tts`, and `com.google.ar.core` *(after `pm clear`)*. **`com.google.ar.core` is DISABLED (not uninstalled)** so Play Store will not auto-reinstall it; the `/data/adb/.hos4_disable_arcore` marker enforces it on every boot. **Google App (`googlequicksearchbox`) and Gemini (`bard`) stay untouched.**
* **Private DNS DoT (`-OnlySetPrivateDns`, menu `E -> 6`):** sets `dns.adguard-dns.com`, a custom DoT hostname (NextDNS / uBlockDNS), or restores stock automatic mode (`opportunistic`). Blocks ad and tracker domains system-wide with `0 %` extra battery drain.
* **Reboot persistence:** package and sub-component states are natively persistent in Android; daemons, flags, `AdServices` kill switches, and the ARCore guard are enforced via `/data/adb/service.d/hos4_extra_clean_persist.sh` with markers `/data/adb/.hos4_extra_g1` and `/data/adb/.hos4_disable_arcore` (**0 mounts in `/proc/mounts`, SUSFS-safe**).
* **Intentionally untouched:** `lbs_dbg_ext` (GPS), `netdiag`, `miteelog` (TEE), `getdump_hal`, `aee_aed*`, `com.xiaomi.ugd` (codeless GPU stub), `com.miui.powerinsight` (bound by `system_server`), `com.xiaomi.joyose`, `com.xiaomi.account` (0 MB signed out), `com.xiaomi.finddevice` (bootloop), `BeautyService` (Sidebar/Game Turbo helper), Google App, and Gemini.

### 1.1. Pre-Debloat Privacy Revocations, Global Telemetry & OTA Blocking (`9` settings)

| Command / Setting Applied | Value | Purpose & Reasoning |
|---|---|---|
| `settings put secure privacy_status_com.miui.msa.global 0` | `0` | Revokes **MIUI System Ads (MSA)** authorization before uninstalling, preventing the system from keeping an active ad consent flag. |
| `settings put secure upload_log_pref 0` + `upload_debug_log_pref 0` | `0` | Disables Xiaomi's *User Experience Program* and automatic diagnostic log uploads. |
| `settings put global multi_cb 0` | `0` | Disables Google *Usage & diagnostics* aggregated device telemetry. |
| `settings put global send_action_app_error 0` | `0` | Prevents Android from preparing and sending automatic app crash/error reports. |
| `settings put global wifi_scan_always_enabled 0` + `ble_scan_always_enabled 0` | `0` | Disables hidden background Wi-Fi and Bluetooth LE location scanning even when both radios are turned off. |
| `settings put secure miui_updater_enable 0` | `0` | Disables automatic Xiaomi OTA updater checks. |
| `settings put global ota_disable_automatic_update 1` | `1` | Blocks automatic background OTA downloads/updates (essential on rooted/custom-kernel devices). |

*(Note: unlike HyperOS 3 Global, `com.miui.daemon` and `com.mediatek.duraspeed` are no longer preinstalled on HyperOS 4 EEA `OS4.0.1.0.XOJEUXM`.)*

---

### 1.2. Preinstalled Apps in `/cust` & `/product/data-app/` Removed (`31`)

*(Removed during initial debloat to start clean; commercial apps can be reinstalled cleanly from Play Store and `/product/data-app/` apps can be restored without flashing the ROM following Section `5.1`.)*

#### Preinstalled Games (`9`)
| App Name | Package Name | Reason |
|---|---|---|
| Block Juggle | `com.block.juggle` | Promotional preinstalled game |
| Block Puzzle | `com.block.puzzle.game.hippo.mi` | Promotional preinstalled game |
| Jewels Blast | `com.jewelsblast.ivygames.Adventure.free` | Promotional preinstalled game |
| Eliminate Intruder 3D | `com.logame.eliminateintruder3d` | Promotional preinstalled game |
| Tile Fun (Triple Crush) | `com.mintgames.triplecrush.tile.fun` | Promotional preinstalled game |
| Word Trip | `com.mintgames.wordtrip` | Promotional preinstalled game |
| Snake (NF) | `com.nf.snake` | Promotional preinstalled game |
| Wood Blast | `com.ordinaryjoy.woodblast` | Promotional preinstalled game |
| Bubble Shooter | `com.sukhavati.gotoplaying.bubble.BubbleShooter.mint` | Promotional preinstalled game |

#### Preinstalled Commercial Apps (`9`)
| App Name | Package Name | Reason |
|---|---|---|
| WPS Office | `cn.wps.moffice_eng` | Promotional preinstalled office suite |
| WPS Office Lite (Xiaomi) | `cn.wps.xiaomi.abroad.lite` | Promotional lightweight WPS edition |
| Booking.com | `com.booking` | Promotional preinstalled app |
| Temu | `com.einnovation.temu` | Promotional shopping app |
| LinkedIn | `com.linkedin.android` | Promotional preinstalled app |
| Netflix | `com.netflix.mediaclient` | Promotional preinstalled app |
| Spotify | `com.spotify.music` | Promotional preinstalled app |
| Facebook | `com.facebook.katana` | Factory preinstalled *(reinstallable cleanly if used)* |
| TikTok | `com.zhiliaoapp.musically` | Factory preinstalled *(reinstallable cleanly if used)* |

#### Bloatware & Utilities in `/product/data-app/` (`13`)
| App Name | Package Name | What It Does |
|---|---|---|
| POCO Community | `com.mi.global.pocobbs` | POCO community forum |
| Mi Store | `com.mi.global.shop` | Official Xiaomi online store |
| Wallpaper Carousel OS4 | `com.miui.android.fashiongallery` | Rotates lockscreen wallpapers with news/ads (`MiGalleryLockScreenGlobalOs4`) |
| Mi Mover | `com.miui.huanji` | Initial phone-to-phone data migration tool |
| Xiaomi Home | `com.xiaomi.smarthome` | Xiaomi smart-home IoT controller |
| Mi Remote | `com.duokan.phone.remotecontroller` | IR blaster remote control |
| Compass | `com.miui.compass` | Compass utility |
| Mi Notes | `com.miui.notes` | Xiaomi notes app |
| Weather | `com.miui.weather2` | Weather app with content/suggestions |
| ShareMe (Mi Drop) | `com.xiaomi.midrop` | Local Xiaomi file transfer |
| Mi Scanner | `com.xiaomi.scanner` | Xiaomi QR & document scanner |
| Google News *(EEA)* | `com.google.android.apps.magazines` | Google News reader (`GoogleNews_arm64_xxhdpi`) |
| Mi Roaming / Virtual SIM *(Global)* | `com.miui.virtualsim` | Xiaomi virtual SIM / international roaming (`MIUIVirtualSim`) |

*(**Kept** in `/product/data-app/`: Gallery Editor `com.miui.mediaeditor`, Calculator `com.miui.calculator`, Clock `com.android.deskclock`, Screen Recorder `com.miui.screenrecorder`, Voice Recorder `com.android.soundrecorder`, and Xiaomi Calendar `com.xiaomi.calendar`.)*

---

### 1.3. System Packages Removed by Script (`98` base + `1` optional GetApps = up to `99`) & Disabled MTK Services (`2`)

#### Ads, Telemetry, Auto-Installers & Factory Tests (`18`)
| App / Service Name | Package Name | What It Does |
|---|---|---|
| MIUI System Ads (MSA) | `com.miui.msa.global` | System ad engine in Xiaomi apps *(used ~184 MB idle RAM)* |
| MIUI Analytics | `com.miui.analytics` | Xiaomi analytics & telemetry collector *(used ~148 MB idle RAM)* |
| MiSight Service | `com.miui.misightservice` | Internal system telemetry & diagnostics |
| MiuiAudioMonitor | `com.miui.audiomonitor` | Background audio monitoring & diagnostics service with network access |
| Bug Report | `com.miui.bugreport` | Captures & sends Xiaomi crash reports |
| Mi Service & Feedback | `com.miui.miservice` | Background Xiaomi support & feedback |
| Third-Party App Assistant | `com.miui.thirdappassistant` | Third-party app tracking/promotion |
| CatchLog | `com.bsp.catchlog` | Hardware debug log capturer |
| DebugLoggerUI | `com.debug.loggerui` | MediaTek engineering log UI |
| System Tracing (Traceur) | `com.android.traceur` | AOSP developer trace recording |
| Device Diagnostics | `com.android.devicediagnostics` | Android hardware diagnostics |
| ConfigurationClient (Kryten) | `com.wdstechnology.android.kryten` | Carrier OMA remote provisioning |
| Play Auto Installs (PAI) | `android.autoinstalls.config.Xiaomi.model` | Auto-installs carrier/OEM bloatware via Play Store |
| LocationEM2 | `com.mediatek.lbs.em2.ui` | MediaTek engineering GPS test menu |
| MDMConfig | `com.mediatek.mdmconfig` | MediaTek modem diagnostics |
| MDMLSample | `com.mediatek.mdmlsample` | MediaTek modem log test client |
| ATMWifiMeta | `com.mediatek.atmwifimeta` | MediaTek Wi-Fi factory test |
| JVFactoryTest (Fingerprint) | `com.jiiov.fingerprint_factorytest` | Fingerprint sensor factory test |

#### Xiaomi Bloatware, Stores, Cloud & OTA (`22` + `1` optional GetApps by confirmation)
| App / Service Name | Package Name | What It Does |
|---|---|---|
| GetApps (Mi Picks) *(optional)* | `com.xiaomi.mipicks` | Official Xiaomi app store *(**kept by default** in case you use it to update system apps; only removed after confirmation in the menu or via `-RemoveGetApps`)* |
| System Updater (OTA) | `com.android.updater` | Checks/downloads system OTA updates |
| System Apps Updater | `com.xiaomi.discover` | Updates Xiaomi apps outside Play Store |
| App Finder / Search | `com.mi.appfinder` | Global search with online suggestions |
| App Vault | `com.mi.globalminusscreen` | Left launcher screen with cards/news |
| Mi Browser | `com.mi.globalbrowser` | Xiaomi web browser with news feed |
| Mi Fitness / Health Global | `com.mi.healthglobal` | Xiaomi health & fitness tracker |
| Cleaner | `com.miui.cleaner` | Xiaomi cleaner powered by CleanMaster/ads |
| Frequent Phrases | `com.miui.phrase` | MIUI frequent text shortcuts |
| Mi Music | `com.miui.player` | Music player with online streaming/ads |
| Mi Video | `com.miui.videoplayer` | Video player with online feed/ads |
| Quick Ball | `com.miui.touchassistant` | Floating circular shortcut menu |
| Yellow Page | `com.miui.yellowpage` | MIUI commercial directory/caller lookup |
| Floating Notifications (Barrage) | `com.xiaomi.barrage` | Scrolling notifications over games |
| Game Center | `com.xiaomi.glgm` | Xiaomi game portal/store *(not Game Turbo)* |
| Tencent Soter Service | `com.tencent.soter.soterserver` | Biometric auth for Chinese payments (WeChat) |
| IFAA Service | `org.ifaa.aidl.manager` | Biometric auth for Chinese payments (Alipay) |
| MIUI Backup | `com.miui.backup` | Proprietary Xiaomi local backup |
| Xiaomi Cloud Backup | `com.miui.cloudbackup` | Automatic Xiaomi Cloud backups |
| Xiaomi Cloud | `com.miui.cloudservice` | Main Xiaomi Cloud service |
| Mi Cloud Sync | `com.miui.micloudsync` | Background Mi Cloud sync |
| Mi Cloud SDK | `com.xiaomi.micloud.sdk` | Xiaomi Cloud client library |
| Xiaomi SIM Activate Service | `com.xiaomi.simactivate.service` | Sends international SMS to activate SIM on Mi Cloud |

#### Meta & Microsoft System Services (`6`)
| App / Service Name | Package Name | What It Does |
|---|---|---|
| Meta App Installer | `com.facebook.system` | Silent background installer for Meta apps |
| Meta App Manager | `com.facebook.appmanager` | Background Meta updater outside Play Store |
| Meta Services | `com.facebook.services` | Persistent auxiliary Meta services |
| Link to Windows (AppManager) | `com.microsoft.appmanager` | Windows PC integration |
| Device Integration Service | `com.microsoft.deviceintegrationservice` | Windows linking background service |
| Cross-Device Service Broker | `com.microsoftsdk.crossdeviceservicebroker` | Microsoft cross-device bridge |

#### Xiaomi Interconnectivity / Cross-Device (`6`)
| App / Service Name | Package Name | What It Does |
|---|---|---|
| Mi Connect Service | `com.xiaomi.mi_connect_service` | Discovery & pairing with Xiaomi tablets/PCs |
| MiLink Service | `com.milink.service` | Wireless projection & MiLink transfer |
| Interconnectivity (Lyra SDK) | `com.xiaomi.continuity.sdkapp` | App continuity across Xiaomi devices |
| Xiaomi Mirror / Cast | `com.xiaomi.mirror` | Screen mirroring to Xiaomi PC/tablet |
| AutoUI Extension | `com.miui.autoui.ext` | Window layout adaptation for tablet/cast mode |
| Mi Share | `com.miui.mishare.connectivity` | Wi-Fi Direct sharing between Xiaomi/Oppo/Vivo |

#### Non-Essential HyperAI (`4`)
| App / Service Name | Package Name | What It Does |
|---|---|---|
| HyperAI Service | `com.xiaomi.aiservice` | Background AI assistant service |
| AI Vision | `com.xiaomi.aiasst.vision` | Xiaomi visual AI recognition |
| Mi AON Service | `com.xiaomi.aon` | Always-on front-camera gaze/presence detection |
| MIUI AICR | `com.xiaomi.aicr` | Local AI depth/layer detection engine *(used ~181 MB idle RAM; if depth wallpaper editing gets stuck on "Detecting layers", restore via `cmd package install-existing com.xiaomi.aicr`)* |

#### Unused AOSP, Printing & Accessibility (`10`)
| App / Service Name | Package Name | What It Does |
|---|---|---|
| Default Print Service | `com.android.bips` | Built-in AOSP Wi-Fi printing |
| Print Spooler | `com.android.printspooler` | Print job manager |
| Google Print Service Recommendation | `com.google.android.printservice.recommendation` | Printer plugin suggestions |
| Basic Daydreams | `com.android.dreams.basic` | Charging screensavers |
| Photo Screensavers | `com.android.dreams.phototable` | Idle photo collage screensaver |
| Android Easter Egg | `com.android.egg` | Hidden Android version mini-game |
| Bookmark Provider | `com.android.bookmarkprovider` | Legacy AOSP bookmarks |
| Partner Bookmarks | `com.android.providers.partnerbookmarks` | Carrier/OEM preset bookmarks |
| TalkBack | `com.google.android.marvin.talkback` | Voice accessibility screen reader |
| Switch Access | `com.google.android.accessibility.switchaccess` | External switch device control |

#### Google Telemetry & Optional Apps (`23`)
| App / Service Name | Package Name | What It Does |
|---|---|---|
| AdServices API | `com.google.android.adservices.api` | Privacy Sandbox / ad targeting |
| Mainline AdServices | `com.google.mainline.adservices` | Mainline Android Ads module |
| Mainline Telemetry | `com.google.mainline.telemetry` | Mainline telemetry module |
| Google Feedback | `com.google.android.feedback` | Sends feedback/error reports to Google |
| Location History | `com.google.android.gms.location.history` | Continuous Google location tracking |
| Google Partner Setup | `com.google.android.partnersetup` | Initial OEM/partner provisioning |
| Data Restore Tool | `com.google.android.apps.restore` | Initial migration from another phone |
| Digital Wellbeing | `com.google.android.apps.wellbeing` | Background screen-time tracker |
| Personal Safety | `com.google.android.apps.safetyhub` | Crash & emergency detection |
| Cross-Device Services | `com.google.ambient.streaming` | Cross-device app streaming |
| OK Google Enrollment | `com.android.hotwordenrollment.okgoogle` | Always-listening "OK Google" enrollment |
| Hey Google Enrollment | `com.android.hotwordenrollment.xgoogle` | Always-listening "Hey Google" enrollment |
| Google Chrome | `com.android.chrome` | Chrome browser *(WebView `150.0.7871.181` stays intact)* |
| YouTube | `com.google.android.youtube` | Official app *(optional; reinstallable from Play Store)* |
| YouTube Music | `com.google.android.apps.youtube.music` | Official app *(optional; reinstallable from Play Store)* |
| Google Photos | `com.google.android.apps.photos` | Google cloud gallery *(native Xiaomi Gallery is kept)* |
| Gmail | `com.google.android.gm` | Google email client |
| Google Maps | `com.google.android.apps.maps` | Google Maps |
| Google Drive | `com.google.android.apps.docs` | Cloud Drive client |
| Google One | `com.google.android.apps.subscriptions.red` | Google One subscriptions & backup |
| Google Meet | `com.google.android.apps.tachyon` | Google video calling |
| Google TV | `com.google.android.videos` | Google TV streaming/rentals |
| Android Auto | `com.google.android.projection.gearhead` | Car dashboard projection |

#### HyperOS 4 EEA / Android 17 Specific (`9` — *skippable with `-SkipExtraHos4`*)
| App / Service Name | Package Name | What It Does |
|---|---|---|
| Federated Compute | `com.google.android.federatedcompute` | Background Google federated ML training |
| On-Device Personalization | `com.google.android.ondevicepersonalization.services` | Android 17 Privacy Sandbox / local personalization |
| Android AICore | `com.google.android.aicore` | Local Gemini Nano OEM stub *(prevents multi-GB local model downloads; cloud Gemini `com.google.android.apps.bard` keeps working)* |
| Search Selector (EEA DMA) | `com.google.android.apps.setupwizard.searchselector` | EU search/browser picker used only during initial setup |
| MediaTek YGPS | `com.mediatek.ygps` | MediaTek engineering GPS satellite test tool |
| CameraTools Beta | `com.xiaomi.cameratools` | Camera debug log dumper (`DumpLogProvider`; does **not** affect native Camera) |
| Google Calendar | `com.google.android.calendar` | Duplicate app *(**Xiaomi Calendar** `com.xiaomi.calendar` and base provider are kept)* |
| Android System Intelligence | `com.google.android.as` | Live Caption, Smart Reply in notifications, and app predictions *(used ~215 MB resident RAM; does not affect Gboard, Autofill, or `com.google.android.tts`)* |
| Private Compute Services | `com.google.android.as.oss` | Background network/model download bridge for `com.google.android.as` |

#### Optional Replacement of Google Phone / Messages / Contacts (Native Global ROM or KSU Module on EEA)
*(**NOT part of automatic debloat.** Choose the method matching your HyperOS 4 ROM region:)*
* **HyperOS 4 Global (`MI`, e.g. `OS4.0.2.0.XOJMIXM`) — *GLOBAL ONLY, NOT EEA*:** all 3 official Xiaomi APKs (`MIUIContactsTGlobal`, `InCallUI`, and `MiuiMmsGlobal`) are already shipped inside `/product/priv-app/` along with their `privapp-permissions` in `/product/etc/permissions/privapp-permissions-miext.xml`. Use **option `T`** in **[HyperOS4_Menu.bat](HyperOS4_Menu.bat)** *(or `.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -OnlySwitchXiaomiTelephonyGlobal`)* to restore them, assign `DIALER`/`SMS`, and uninstall the `4` Google apps **without installing any KSU module**. *(The script automatically verifies the ROM is **not** EEA and all 3 stock APKs exist before touching Google apps.)*
* **HyperOS 4 EEA (`EU`, e.g. `OS4.0.1.0.XOJEUXM`):** EEA does not ship `MIUIContactsTGlobal` or `InCallUI` in `/product/priv-app/`, so install the optional KSU module `Xiaomi_Dialer_InCallUI_Messages_HOS4_EEA_v1.2-HOS4.zip` *(Step `7` / Section `2`: on boot after verifying all 3 Xiaomi apps loaded cleanly, it automatically removes the `4` Google/overlay packages, sets `DIALER`/`SMS`, and restores them automatically on uninstall).*

| Action | App Name | Package Name | Role / Function |
|---|---|---|---|
| **Removed** | Google Phone | `com.google.android.dialer` | Replaced by native Xiaomi dialer |
| **Removed** | Google Messages | `com.google.android.apps.messaging` | Replaced by native Xiaomi Messages |
| **Removed** | Google Contacts | `com.google.android.contacts` | Replaced by native Xiaomi Contacts |
| **Removed** | MIUI Google Phone Overlay | `com.android.phone.cust.overlay.miui` | Overlay forcing Google Dialer |
| **Active (KSU module)** | Xiaomi Phone & Contacts | `com.android.contacts` | Default **`DIALER`** role (`18.30.00.75`) |
| **Active (KSU module)** | Xiaomi InCallUI | `com.android.incallui` | Call screen + recorder (`40.01.64`, `targetSdk 37`) |
| **Active (KSU module)** | Xiaomi Messages Global | `com.android.mms` | Default **`SMS`** role (`18.0.0.54-gl`) |
| **Active (ROM)** | MTK Call Recorder | `com.mediatek.callrecorder` | `CallRecorderService` present |

#### Disabled MediaTek Voice Services (`pm disable-user --user 0`, `2`)
| Service Name | Package Name | What It Does & Why Disabled |
|---|---|---|
| MTK Voice Command | `com.mediatek.voicecommand` | MediaTek hardware voice command listener *(user-disabled without removing the `UID 1000` package)* |
| MTK Voice Unlock | `com.mediatek.voiceunlock` | MediaTek voice unlock (unused) |

---

### 1.4. Essential Kept Packages (HyperOS 4 EEA Red List)

| Name | Package | Why It Is Kept |
|---|---|---|
| POCO Launcher / HyperOS Launcher *(mod)* | `com.mi.android.globallauncher` / `com.miui.home` | Home screen, gestures & Recents (active `HOME`) |
| SystemUI Plugin / FreeStyle Control Centre *(mod)* | `miui.systemui.plugin` | Control Center & quick toggles |
| System UI | `com.android.systemui` | Status bar, notifications & lock screen |
| Xiaomi Security / Modded Security Center *(mod)* | `com.miui.securitycenter` | Permissions, battery, Game Turbo & core security |
| Security Add-on & Core | `com.miui.securityadd`, `com.miui.securitycore` | Game Turbo engine, floating windows & security services |
| PowerKeeper & PowerInsight *(HOS4)* | `com.miui.powerkeeper`, `com.miui.powerinsight` | Thermal profiles, refresh rate, power & battery stats |
| Joyose & GPU Game Driver *(MT6899)* | `com.xiaomi.joyose`, `com.mediatek.mt6989.gamedriver` | Thermal/gaming profiles & Dimensity 8400-Ultra GPU driver |
| TouchService & NovaJarvis | `com.xiaomi.touchservice`, `com.novatek.novavis` | Touch calibration & display processing |
| HyperComm, VsimCore & ModemTestBox | `com.xiaomi.hypercomm`, `com.miui.vsimcore`, `com.xiaomi.mtb` | HyperOS comms, modem/radio support & dormant `UID 1000` package *(if you don't use Xiaomi Virtual SIM/roaming, `vsimcore` can optionally be disabled via Group 2C)* |
| MIUI Global Layout | `com.mi.globallayout` | Global UI layout adaptation |
| Find Device | `com.xiaomi.finddevice` | Prevents bootloop on HyperOS *(never uninstall)* |
| Xiaomi Push (XMSF) | `com.xiaomi.xmsf` | System push notification framework *(optionally disabled alongside `xmsfkeeper` in Group 2B if you don't use Xiaomi Mi Push; Google FCM stays intact)* |
| Gallery, HOS4 Plugin & Editor | `com.miui.gallery`, `com.hyper.gallery.plugin`, `com.miui.mediaeditor` | Native photo/video viewer, HOS4 plugin & editor |
| Camera & CameraMind *(HOS4)* | `com.android.camera`, `com.xiaomi.cameramind` | Native Xiaomi Camera & AI camera engine *(removing `cameramind` crashes Camera)* |
| File Manager, Calendar & Sync | `com.mi.android.globalFileexplorer`, `com.xiaomi.calendar`, `com.google.android.syncadapters.calendar` | Native Xiaomi file explorer, calendar & Google Calendar sync adapter *(Global `XOJMIXM`)* |
| Active Telephony & HyperPhone Layer | `com.android.contacts`, `com.android.incallui`, `com.android.mms`, `com.mediatek.callrecorder`, `com.xiaomi.phone`, `com.xiaomi.incallui` | Native Xiaomi suite *(restored natively from `/product/priv-app/` via **option `T`** on Global `XOJMIXM`, or via KSU module on EEA)* |
| Android Developer Verifier *(Android 17)* | `com.google.android.verifier` | Android 17 APK verification service *(uninstalling via `pm uninstall` can break sideloading; neutralize it safely alongside `SafetyCore`, `Key Verifier`, and **Play Auto Installs** with module `#14` `HyperOS 4 Sorry Google Placeholders v1.1 + Anti-PAI`)* |
| Gboard & Gemini | `com.google.android.inputmethod.latin`, `com.google.android.apps.bard` | Default keyboard & cloud assistant |
| WebView, GMS, Play Store | `com.google.android.webview`, `com.google.android.gms`, `com.android.vending` | Web engine (`150.0.7871.181`), Play Services & Play Store |
| KernelSU Next | `com.rifsxd.ksunext` | Kernel-level root manager |

---

## 2. KernelSU Next Module Stack for HyperOS 4 (Clean Setup & 16-Module Catalog)

> [!TIP]
> **Recommended clean AOSP stack (active live-verified setup on Global `OS4.0.2.0.XOJMIXM` — `7` modules, *no* `DisableApkVerification`):**
> `Hybrid Mount 6.2.6` + `Zygisk Next 1.5.3` + `SUSFS v2.4.0-R28` + `HMA-OSS oss-179` + **`Sorry Google Placeholders v1.1 + Anti-PAI`** + **`OptiHyperOS AOSP Efficiency v2.3`** + **`Official Launcher for POCO v1.1`** (`8.01.03.1383`).

> [!NOTE]
> Installing **all of these modules is completely optional**. This table reflects the **complete live-verified catalog** on HyperOS 4 / Android 17 (SDK 37); **do not install `#6` (`HyperOS 4 Launcher Mod`) and `#15` (`HyperOS 4 Official Launcher for POCO`) at the same time**, as both replace the system launcher. All **8 custom modules** (`#10`–`#16`, plus the `[POCO Fix]` build of `#6`) are hosted with full changelogs at **[POCO-X7-Pro-HyperOS4-KSU-Modules](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules)**.

| # | Module (`id`) | Version | Verified Status / Purpose | Where to Get It |
|---:|---|---|---|---|
| 1 | **Hybrid Mount** (`hybrid_mount`) | `6.2.6` | Mounting metamodule (`OverlayFS` / `Magic Mount` / `VFS`) required in KernelSU Next v3+ (`degraded = false`, `0` errors, native `.remove` whiteouts) | [GitHub — Hybrid-Mount/meta-hybrid_mount](https://github.com/Hybrid-Mount/meta-hybrid_mount) |
| 2 | **Zygisk Next** (`zygisksu`) | `1.5.3 (880)` | Standalone Zygisk injection for KernelSU (`[✅zygote, KernelSU 33365]`, `0` errors on Android 17) | [GitHub — Dr-TSNG/ZygiskNext](https://github.com/Dr-TSNG/ZygiskNext) |
| 3 | **SUSFS-FOR-KERNELSU** (`susfs4ksu`) | `v2.4.0-R28` | Hides root traces, mounts, and custom kernel (`status: ✅ SuS`, `verifiedboot = green`, `flash_locked = 1`) | [GitHub — sidex15/susfs4ksu-module](https://github.com/sidex15/susfs4ksu-module) |
| 4 | **HMA-OSS Zygisk** (`hma_oss_zygisk`) | `oss-179` | *Hide My Applist OSS* Zygisk backend (`[✅ System service loaded]`, paired with the `org.frknkrc44.hma_oss` app); hides installed apps (root/mods) from other apps | [GitHub — frknkrc44/HMA-OSS](https://github.com/frknkrc44/HMA-OSS/) |
| 5 | **DisableApkVerification** (`DisableApkVerification`) | `v4` | Disables strict APK signature verification for third-party UI mods (`#6`–`#9`). *Not needed for the clean official stack.* | [GitLab — mods-center/Apk-Signature-Verification-Patch](https://gitlab.com/mods-center/Apk-Signature-Verification-Patch) |
| 6 | **HyperOS 4 Launcher Mod (Rust/Flutter)** (`hyperos_rust_launcher_mod`) | `v1.4` / `v1.4-poco` | Replaces POCO Launcher with patched HyperOS 4 Launcher (`com.miui.home` `8.01.02.9258`) + `HyperLauncherExt` (`3.9`). **Recommended for POCO:** use the **[`v1.4-poco`](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases/tag/rustlauncher-v1.4-poco)** build (POCO fix built in). *Official unmodded alternative: `#15`.* | [Original GitLab — Mods Center](https://gitlab.com/mods-center/HyperOS-Rust-Launcher-Mod) · [Release `rustlauncher-v1.4-poco`](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases/tag/rustlauncher-v1.4-poco) · [Telegram](https://t.me/kashis_cringey_stuffs) |
| 7 | **Modded Security Center** (`security_app_mod`) | `v8` | Patched Security Center and Game Turbo (`com.miui.securitycenter` `13.8.0-261020.0.1`, *optional*) | [GitLab — mods-center/HyperOS-Security-Center](https://gitlab.com/mods-center/HyperOS-Security-Center) |
| 8 | **NewUI Package Installer V3** (`newui_package_installer`) | `3.0` | Redesigned package installer (`com.google.android.packageinstaller` `17-15544436`, *optional*) | [GitLab — mods-center/Package-Installer](https://gitlab.com/mods-center/Package-Installer) |
| 9 | **FreeStyle Control Centre Mod** (`freestyle_plugin_mod`) | `v1` | Customizable Control Center (`miui.systemui.plugin` `18.3.2.34.0`, *optional*) | [GitLab — mods-center/FreeStyle-Control-Center](https://gitlab.com/mods-center/FreeStyle-Control-Center) |
| 10 | **Xiaomi Dialer, InCallUI & Messages** (`xiaomi_dialer_mms_hos4_eea`) | `v1.2-HOS4` | Installs native Xiaomi Phone/Contacts, InCallUI (+ call recorder), and Messages on EEA (`/system_ext/priv-app/`, `65` `privapp-permissions`). *Not needed on Global `XOJMIXM` — use **option `T`**.* | [Releases — `dialer-v1.2-HOS4`](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases/tag/dialer-v1.2-HOS4) · [Files](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/tree/main/Xiaomi_Dialer_InCallUI_Messages_HOS4_EEA) |
| 11 | **HyperOS 4 Flagship Visual Unlock (`rodin`)** (`hos4_flagship_visual_rodin`) | `v2.0.1` | **Native KernelSU Next WebUI** (`8` toggles, 3 quick presets): `Advanced Textures`, `Liquid Glass`, `Visual Gen 5/6`, `Computility V1/V2`, **Stacked Recents** on stock POCO Launcher *(requires neither `Hybrid Mount` nor `DisableApkVerification`)* | [Releases — `visual-v2.0.1`](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases/tag/visual-v2.0.1) · [Files](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/tree/main/HyperOS4_Flagship_Visual_Unlock_rodin) |
| 12 | **HyperOS 4 90Hz Refresh Rate Unlock (`rodin`)** (`hos4_90hz_unlock_rodin`) | `v1.0` | Dynamically patches `rodin.xml` to add **`90 Hz`** alongside `60` and `120 Hz` in *Settings → Display* *(requires `Hybrid Mount`, does **not** require `DisableApkVerification`)* | [Releases — `refresh90hz-v1.0`](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases/tag/refresh90hz-v1.0) · [Files](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/tree/main/HyperOS4_90Hz_Unlock_rodin) |
| 13 | **HyperOS 4 5 Notification Icons (`rodin`)** (`hos4_5_notif_icons_rodin`) | `v1.0` | Lightweight static RRO overlay in `/product/overlay/` enabling **`1 / 3 / 5 icons`** in the status bar *(requires `Hybrid Mount`, does **not** require `DisableApkVerification`)* | [Releases — `notif5icons-v1.0`](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases/tag/notif5icons-v1.0) · [Files](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/tree/main/HyperOS4_5_Notif_Icons_rodin) |
| 14 | **HyperOS 4 Sorry Google Placeholders (`v6.7`) + Anti-PAI** (`hos4_sorry_google_placeholders`) | `v1.1` | Replaces `com.google.android.verifier`, `safetycore`, and `contactkeys` with empty placeholders (`v6.7`, `vc=99999`, `0` perms) and from **`v1.1`** hides `PlayAutoInstallStubApp` (`PAI`) & `AndroidDeveloperVerifier/oat` via **true non-destructive whiteout** (`whiteouts=2, opaque=0`, zero reinstalls; does **not** require `DisableApkVerification`) | [Releases — `sorrygoogle-v1.1`](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases/tag/sorrygoogle-v1.1) · [Files](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/tree/main/HyperOS4_SorryGoogle_Placeholders_rodin) |
| 15 | **HyperOS 4 Official Launcher for POCO (`rodin`)** (`hos4_official_launcher_rodin`) | `v1.1` | Replaces POCO Launcher with the **unmodified official Xiaomi-signed HyperOS 4 Launcher** (`com.miui.home` **`RELEASE-8.01.03.1383-261207-12101349-R`**, `hyperos.rustruntime.v5`), non-destructive `MiLauncherGlobal` whiteout & `42` `privapp-permissions` (does **not** require `DisableApkVerification`; **do not pair with `#6`**) | [Releases — `launcher-v1.1`](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases/tag/launcher-v1.1) · [Files](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/tree/main/HyperOS4_Official_Launcher_rodin) |
| 16 | **HyperOS 4 OptiHyperOS AOSP Efficiency (`rodin`)** (`opti_hyperos_rodin`) | `v2.3` | **AOSP-style efficiency module with native WebUI** (`0` mounts, SUSFS-safe & EVONIX-safe, **zero overlap** with `Debloat-Optimize v1.5`): persistent VM/ZRAM tuning (`page-cluster=0`, `swappiness`, `vfs=60`, `stat_interval=10`), LMKD/ART `system.prop`, UFS `iostats=0` (preserves `adios`/`cpq`), `background`/`system-background` `uclamp` (leaves PowerHAL in control of `top-app`), Doze & Phantom Procs/Freezer | [Releases — `optihyperos-v2.3`](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases/tag/optihyperos-v2.3) · [Files](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/tree/main/HyperOS4_OptiHyperOS_AOSP_rodin) |

*(Specific requirements: **SUSFS-FOR-KERNELSU** requires a SUSFS-enabled kernel such as EVONIX; **HMA-OSS Zygisk** requires **Zygisk Next** — module `#2` — plus its companion app `org.frknkrc44.hma_oss`; UI mods `#6` through `#9` require **DisableApkVerification** — module `#5` — installed and rebooted beforehand; custom modules `#10`, `#12`, `#13`, and `#15` require **Hybrid Mount** — module `#1` — without needing `DisableApkVerification`, `#14` uses `Hybrid Mount` true whiteouts with `mount --bind` fallback, and **`#11` & `#16` require neither**.)*

> [!WARNING]
> **UI mod compatibility with Android 17 (SDK 37):** only use updated releases compatible with **HyperOS 4 / Android 17** (such as the versions listed above). Flashing older mods built for HyperOS 3 can cause `SystemUI` crashes or bootloops.

### 2.1. Quick Guide to Installing Modules and Mods on KernelSU Next (Optional)

> [!NOTE]
> This procedure applies **only to KernelSU / KernelSU Next** *(other root managers may require different steps)*.

1. **Disable «Unmount modules by default» *(mandatory for mounting system modules)*:**
   * Open **KernelSU Next → Settings tab** and disable **Unmount modules by default**.
2. **Install the Hybrid Mount metamodule *(mandatory in KernelSU Next v3+ for modules containing a `system/` folder)*:**
   * Download and install **[Hybrid Mount (`6.2.6`, Releases)](https://github.com/Hybrid-Mount/meta-hybrid_mount/releases)**, choose **OverlayFS** or **Magic Mount** *(**OverlayFS** typically has fewer issues, though both work)*, and **reboot**.
3. **Install base modules and *(optional)* the native Xiaomi telephony module:**
   * Install **[Zygisk Next (`1.5.3`)](https://github.com/Dr-TSNG/ZygiskNext/releases)**, **[SUSFS-FOR-KERNELSU (`v2.4.0-R28`)](https://github.com/sidex15/susfs4ksu-module/releases)**, and **[HMA-OSS](https://github.com/frknkrc44/HMA-OSS/releases)** *(if used)*, rebooting and verifying clean startup.
   * *(Optional — only if you want native Xiaomi telephony apps on EEA)* Download and install **[Xiaomi_Dialer_InCallUI_Messages_HOS4_EEA_v1.2-HOS4.zip (Release `dialer-v1.2-HOS4`)](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases/tag/dialer-v1.2-HOS4)** and **reboot** *(requires Steps `1` and `2`, but does **not** require `DisableApkVerification`)*. This module installs Xiaomi **Phone/Contacts**, **InCallUI (with call recorder)**, and **Messages** into `/system_ext/priv-app/` with `65` `privapp` permissions for Android 17; on boot, after verifying all 3 Xiaomi apps loaded properly, it **automatically removes Google telephony apps** (`com.google.android.dialer`, `com.google.android.apps.messaging`, `com.google.android.contacts`, and `com.android.phone.cust.overlay.miui`) and assigns **`DIALER = com.android.contacts`** and **`SMS = com.android.mms`** *(and if you uninstall the module in KernelSU Next, it automatically restores Google's apps on reboot)*.
   * *(Optional — only if you want Advanced Textures + Liquid Glass, native Stacked Recents on stock POCO Launcher, and flagship animations on POCO X7 Pro)* Download and install **[HyperOS4_Flagship_Visual_Unlock_rodin_v2.0.1.zip (Release `visual-v2.0.1`)](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases/tag/visual-v2.0.1)** and **reboot** *(requires neither `Hybrid Mount` nor `DisableApkVerification`; features a **bilingual ES/EN WebUI inside KernelSU Next → Modules → WebUI** with 5 default-ON toggles + 3 optional stock-OFF toggles such as `COMPUTILITY_V2_CPU`, `FREEFORM_SHADOW`, and `FREEFORM_CORNER`, detailing what each switch enables/disables plus 3 quick presets)*. After rebooting, go to *Settings → Display & brightness → Advanced textures* to switch between **Transparent (Liquid Glass)** and **Classic**, and *Settings → Home screen → Arrange items in Recents* to pick **Stacked**.
   * *(Optional — only if you want the native `90 Hz` option alongside `60` and `120 Hz` in Settings)* Download and install **[HyperOS4_90Hz_Unlock_rodin_v1.0.zip (Release `refresh90hz-v1.0`)](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases/tag/refresh90hz-v1.0)** and **reboot** *(requires Steps `1` and `2`, does **not** require `DisableApkVerification`, and dynamically patches `rodin.xml` at install time)*. After rebooting, **60 / 90 / 120 Hz** will appear under *Settings → Display & brightness → Refresh rate → Custom*.
   * *(Optional — only if you want up to `5` notification icons in the status bar)* Download and install **[HyperOS4_5_Notif_Icons_rodin_v1.0.zip (Release `notif5icons-v1.0`)](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases/tag/notif5icons-v1.0)** and **reboot** *(requires Steps `1` and `2`, does **not** require `DisableApkVerification`; lightweight static RRO overlay leaving `Settings.apk` and `SystemUI` untouched)*. After rebooting, **1 / 3 / 5 icons** will appear under *Settings → Notifications & status bar → Customize icon display*.
   * *(Optional — only if you want to neutralize `Android Developer Verifier`, `SafetyCore`, and `Key Verifier` with empty placeholders and hide **Play Auto Installs** permanently via whiteout)* Download and install **[HyperOS4_SorryGoogle_Placeholders_rodin_v1.1.zip (Release `sorrygoogle-v1.1`)](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases/tag/sorrygoogle-v1.1)** and **reboot** *(uses `Hybrid Mount` true `.remove` whiteouts or `mount --bind` fallback, does **not** require `DisableApkVerification`, and cleanly reverts on uninstall)*.
   * *(Optional — recommended for clean setups: AOSP-style efficiency for RAM/ZRAM/LMKD/UFS/`uclamp`/Doze with native WebUI)* Download and install **[HyperOS4_OptiHyperOS_AOSP_rodin_v2.3.zip (Release `optihyperos-v2.3`)](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases/tag/optihyperos-v2.3)** and **reboot** *(requires neither `Hybrid Mount` nor `DisableApkVerification`, adds **0 mounts** in `/proc/mounts`, and has **zero overlap** with `Debloat-Optimize v1.5`)*.
   * *(Optional — only if you want to replace POCO Launcher with the **unmodified official HyperOS 4 Launcher** `RELEASE-8.01.03.1383` instead of a third-party mod)* Download and install **[HyperOS4_Official_Launcher_rodin_v1.1.zip (Release `launcher-v1.1`)](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases/tag/launcher-v1.1)** and **reboot** *(requires Steps `1` and `2`, does **not** require `DisableApkVerification`, must not be combined with `HyperOS 4 Launcher Mod`, and restores POCO Launcher on uninstall)*.
4. ***(Only if you want Android 17-compatible system UI mods — strictly requires Steps `1` and `2` above: «Unmount modules by default» disabled + Hybrid Mount installed and rebooted)*** **Install `DisableApkVerification` and your UI mods:**
   * Without both prerequisites (Steps `1` and `2`), system files from `DisableApkVerification` and UI mods will not mount.
   * First download and install the latest HyperOS 4-compatible version of **[DisableApkVerification (`v4`)](https://gitlab.com/mods-center/Apk-Signature-Verification-Patch)** and **reboot**.
   * Then install your desired UI mods from the table above (**[HyperOS 4 Launcher Mod](https://gitlab.com/mods-center/HyperOS-Rust-Launcher-Mod)**, **[Modded Security Center](https://gitlab.com/mods-center/HyperOS-Security-Center)**, **[NewUI Package Installer V3](https://gitlab.com/mods-center/Package-Installer)**, **[FreeStyle Control Centre Mod](https://gitlab.com/mods-center/FreeStyle-Control-Center)**), rebooting after installation.
5. ***(Only if installing HyperOS 4 Rust Launcher Mod `hyperos_rust_launcher_mod` on POCO)*** **Apply the POCO compatibility fix (2 ways available) & widgets recommendation:**
   * On `POCO` devices, `PackageManagerServiceImpl.initIgnoreApps()` skips `/product/priv-app/MiuiHome` whenever `/product/priv-app/MiLauncherGlobal` exists (and both launchers share `14` `ContentProvider` authorities, so they cannot coexist). There are **two ways** to get it running on POCO:
     * **Method 1 — Install Kashi's official module and apply the fix with the script:** flash the official module from **[GitLab (`mods-center/HyperOS-Rust-Launcher-Mod`)](https://gitlab.com/mods-center/HyperOS-Rust-Launcher-Mod)** in KernelSU Next and, **before rebooting**, open **[HyperOS4_Menu.bat](HyperOS4_Menu.bat)** and run **option `4`** *(or `.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -OnlyFixRustLauncherPoco`)*; then **reboot**. This non-destructively creates inside the module: `system.prop` (`ro.miui.product.home=com.miui.home`), the `MiLauncherGlobal/.remove` whiteout for Hybrid-Mount *(or standard `mknod c 0 0` on plain OverlayFS)*, appends `com.mi.appfinder.normal.permission.FINDER_ACCESS` to `privapp-permissions-com.miui.home-mod.xml` for Android 17 (`enforce`), and clears the stale scan cache *(if you later update from GitLab, run option `4` again before rebooting)*.
     * **Method 2 — Install our modified build with the POCO fix built in (no script required):** download and flash **[HyperOS4_RustLauncherMod_v1.4_POCO_Fix.zip (Release `rustlauncher-v1.4-poco`)](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases/tag/rustlauncher-v1.4-poco)** *(keeps all original binaries by **🅺🅰🆂🅷🅸 / Mods Center** from [GitLab](https://gitlab.com/mods-center/HyperOS-Rust-Launcher-Mod) untouched)*, which applies the full POCO fix automatically on install and only requires a **reboot**.
   * With either method, to revert to POCO Launcher at any time simply disable or remove the module in KernelSU Next and reboot.
   * **Recommended if you want HyperOS / MIUI Super Widgets:** install alongside **[HyperOS App Vault (`mods-center/HyperOS-App-Vault`)](https://gitlab.com/mods-center/HyperOS-App-Vault)**, open **HyperLauncherExt → Widget picker (App Vault) → `MIUI App Vault`**, and restart the launcher.
   * **Other launcher alternatives:** **[HyperOS 4 Official Launcher for POCO (`launcher-v1.1`)](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases/tag/launcher-v1.1)** *(unmodified official APK `8.01.03.1383`, does not require `DisableApkVerification`)* or the traditional modded launcher at **[GitLab — mods-center/HyperOS-Launcher](https://gitlab.com/mods-center/HyperOS-Launcher)** *(never install two launcher modules at the same time)*.

> [!IMPORTANT]
> **Always reboot after installing modules** and never mix UI mods without verifying Android 17 compatibility.

---

## 3. Active Tweaks & ART `speed` Compilation (Explained)

### 3.1. Persistent Tweaks Applied (Kernel & Multitasking Untouched)

| Command / Setting | Active Value | What It Does |
|---|---|---|
| `setprop persist.traced.enable 0` + `stop traced` + `stop traced_probes` | `0` (`stopped`) | Disables the **Perfetto** performance tracing daemon (`traced` and `traced_probes`), used only for developer profiling and consuming background RAM/CPU unnecessarily. |
| `setprop persist.sys.misight.detectswtich 0` + `ue_mode off` + `stop misight` | `0` / `off` (`stopped`) | Stops Xiaomi's native **MiSight** event/telemetry daemon (`/system_ext/bin/misight`) and keeps it stopped on every boot via `/data/adb/service.d/block_pai_hos4.sh` to prevent continuous local metrics collection. |
| `settings put system power_center_5g_save_mode 0` | `0` | Disables HyperOS's aggressive 5G battery saver to prevent unnecessary downgrades from 5G to 4G when coverage is available. |
| Boot Guard (`/data/adb/service.d/block_pai_hos4.sh`) + `pai_selection_page_complete = 1` + `send_action_app_error = 0` | Active | Removes any **Play Auto Installs** (`android.autoinstalls.config.Xiaomi.model`) update that Google Play Store tries to re-enable in `/data/app/` on sign-in and re-applies `stop misight` + `send_action_app_error = 0` on every boot *(since `init.misight.rc` and Android reset them at startup)*, adding zero `/proc/mounts` entries (100 % SUSFS-friendly and reverted by script `02`). |
| `cmd package compile -m speed -f <package>` | `speed` | Ahead-of-time (**AOT**) compiles all app DEX code into native `arm64` machine code. Reduces CPU load, avoids on-the-fly JIT compilation, and improves app launch and animation smoothness. |

### 3.2. Verified ART `speed` Compilation Coverage (Post-Modules & Apps)
* **When to run:** once your final modules/mods and all personal apps are installed, run **option `5`** in **[HyperOS4_Menu.bat](HyperOS4_Menu.bat)** *(or `.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -OnlyArtCompile -CompileUserApps`)*. It does not uninstall anything, requires no reboot, and prints live `[i/N]` progress.
* **Core block coverage (`28` candidates, automatically skipping absent ones):** includes SystemUI, `miui.systemui.plugin`, Settings, Security, Game Turbo (`securityadd`), Package Installer, Camera, Gallery/Plugin/Editor, Phone/InCallUI/Messages, Wallpapers, File Manager, Gboard, Calendar, Clock, Calculator, Screen Recorder, and Voice Recorder.
* **Verified result on `OS4.0.2.0.XOJMIXM` (`18 / 18` core apps with DEX + `38 / 38` user apps with DEX in `arm64: [status=speed]`, `0` failures):** `miui.systemui.plugin` and `com.google.android.packageinstaller` move from `run-from-apk` to `speed`; the `2` DEX-less core apps (`com.miui.home` Rust/Flutter and `com.miui.gallery`) and `2` empty DEX-less placeholders (`com.google.android.contactkeys` and `com.google.android.safetycore`) are skipped cleanly.

### 3.3. Privacy, Memory, USB ADB & Root Hiding (Post-Module Checklist)

Package debloat plus the global settings in Section `1.1` eliminates the vast majority of Xiaomi and Google telemetry. To also cut off embedded SDKs (`miadsdk`, `AdMob`, `OneTrack`, `Firebase`), protect flash endurance, and finalize root hiding for banking/gaming apps, apply these complementary steps:

1. **The 2 manual Google account toggles:** go to *Settings → Google → All services → **Usage & diagnostics*** and turn it **OFF**; then go to *Settings → Google → All services → **Ads*** and tap **Delete advertising ID** *(prevents cross-app ad profiling)*.
2. **Enable system-wide Private DNS (`DoT`):** configure it directly from **[HyperOS4_Menu.bat](HyperOS4_Menu.bat)** (**option `E -> 6`** / `-OnlySetPrivateDns -PrivateDnsHost "dns.adguard-dns.com"`), or manually under *Settings → More connectivity options → Private DNS* using `dns.adguard-dns.com`, **uBlockDNS**, or **NextDNS**. It blocks ad and telemetry domains system-wide with `0 %` extra battery drain.
3. **Optional cleanup if using `NewUI Package Installer V3` & kept Xiaomi stock apps:**
   * Inside **File Manager**, **Security**, and **Themes**, toggle off *Receive recommendations / Personalized ads* in their in-app settings.
   * If you installed `NewUI Package Installer V3` (`com.google.android.packageinstaller`), Xiaomi's duplicate installer (`com.miui.global.packageinstaller`) becomes redundant with active OneTrack/Firebase SDKs; use **option `P`** in **[HyperOS4_Menu.bat](HyperOS4_Menu.bat)** *(or `.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -OnlyRemoveMiuiInstaller`)* to remove it after automatically verifying the new installer is active.
4. **Verify «Memory extension» is turned off (`persist.miui.extm.enable = 0`):** go to *Settings → Additional settings → Memory extension* and make sure it stays disabled (*Off*). With `12 GB` physical RAM + `12 GB` stock `lz4` ZRAM, disk-backed UFS swap is unnecessary and causes extra flash wear.
5. **Root-hiding checklist for strict banking or gaming apps:**
   * **`HMA-OSS` (mandatory `config.json`):** having the Zygisk backend loaded **hides nothing on its own** until you open **HMA-OSS**, create a *Blacklist* template containing `KernelSU Next` (`com.rifsxd.ksunext`), `HMA-OSS` (`org.frknkrc44.hma_oss`), and root tools (e.g. `Swift Backup`), and assign it under `Scope` to your banking, payment, or gaming apps.
   * **`TrickyStore` (clean `target.txt`):** keep only `com.google.android.gms!`, `com.google.android.gsf!`, `com.android.vending!`, and real apps requiring key attestation (avoid leaving stock utilities or empty placeholders inside `target.txt`).
   * **`SUSFS` (`spoof_uname`):** if a banking app flags the custom `EVONIX` kernel string returned by `uname -r`, enable `uname` spoofing in the **SUSFS** WebUI.
   * *(Optional)* **Enable «Install via USB» & «USB debugging (Security settings)» via root:** if Xiaomi blocks `adb install` with `INSTALL_FAILED_USER_RESTRICTED` or prompts for a Mi Account/SIM, run menu **option `U`** (`-OnlyEnableAdbUsbSecurity`).

---

## 4. Live Audit Results on the Test Device

### 4.1. Clean AOSP-Style Stack — HyperOS 4.0.2.0 Global (`OS4.0.2.0.XOJMIXM` + `v1.5` + `7` Modules)
* **System & modules (`7/7` active, zero `DisableApkVerification`):** **`6.6.144-EVONIX-HOS-V4.6.1`**, KernelSU Next `v3.4.2`, **SELinux `Enforcing`**, `Hybrid Mount 6.2.6` (`whiteouts=3, opaque=0, degraded=false`), `Zygisk Next 1.5.3`, `SUSFS v2.4.0-R28`, `HMA-OSS oss-179`, **`Sorry Google Placeholders v1.1 + Anti-PAI`** (`PlayAutoInstallStubApp` & `AndroidDeveloperVerifier/oat` hidden via whiteout; `3/3` `v6.7` placeholders exact), **`OptiHyperOS AOSP Efficiency v2.3`** (`0` mounts, 1:1 kernel match), and **`Official Launcher for POCO v1.1`** (`com.miui.home RELEASE-8.01.03.1383`, `78` permissions granted, `0` `privapp` errors).
* **Privacy, ads & telemetry (`v1.5`):** `ad_aaid = null`, `activity_starts_logging_enabled = 0`, `personalized_ad_enabled = 0`, `upload_apk_enable = 0`, **`8/8` `AdServices` kill switches (`sync = persistent`)**, **`6/6` daemons stopped** (`bt_dump`, `wifi_dump`, `emdlogger`, `charge_logger`, `mobile_log_d`, `vendor.mbrain-default`), **`6` optional Group 2C apps disabled** including **`com.google.ar.core`** with `/data/adb/.hos4_disable_arcore` (Google App & Gemini untouched), **Private DNS `dns.adguard-dns.com`**, native Xiaomi telephony (`DIALER=com.android.contacts`, `SMS=com.android.mms`), and **`PAI` 100% absent**.
* **Memory, stability & health:** **`7.57 GB` available RAM (`MemAvailable`)** of `11.03 GB` usable, **ZRAM `3.72×` ratio** (`442 MB` compressed into `119 MB` physical under `OptiHyperOS v2.3`), `Wake Locks: size=0`, **`0` crashes**, **`0` tombstones**, **`0` ANRs**, and **`0` `privapp` errors**.

### 4.2. Previous Full Catalog — HyperOS 4 EEA (`OS4.0.1.0.XOJEUXM`, `15` Modules)
* **System & security:** **HyperOS 4 EEA (`OS4.0.1.0.XOJEUXM`)** · Android 17 (SDK 37 · patch `2026-11-01`) · **`6.6.144-EVONIX-HOS-V4.6.1`** · **SELinux `Enforcing`** · **`verifiedboot = green`** · **`flash_locked = 1`** *(with SUSFS `v2.4.0-R28` active)* · **`15 / 15` verified KernelSU Next modules** (**Hybrid Mount `6.2.6`**: `OverlayFS`, `degraded = false`, `0` errors; **Zygisk Next `1.5.3`**, **SUSFS `v2.4.0-R28`**, **HMA-OSS `oss-177`** `[✅ System service loaded]`, **DisableApkVerification `v4`**, **HyperOS 4 Launcher Mod `v1.4`** or **HyperOS 4 Official Launcher for POCO `v1.0`** `[com.miui.home RELEASE-8.01.03.330, 78 permissions granted, 0 privapp errors]`, **Modded Security Center `v8`**, **NewUI Package Installer `3.0`**, **FreeStyle Control Centre `v1`**, **Xiaomi Dialer/InCallUI/Messages `v1.2-HOS4`**, **HyperOS 4 Flagship Visual Unlock `v1.1`** `[isBionicsEnabled=true, computilityLevel=2025-5, GLASS_FAILS=0]`, **HyperOS 4 90Hz Refresh Rate Unlock `v1.0`** `[modeId=4, 90.0 Hz]`, **HyperOS 4 5 Notification Icons `v1.0`** `[STATE_ENABLED, mPriority=61, iconLimit=5]`, **HyperOS 4 Sorry Google Placeholders `v1.0`** `[3/3 packages at v6.7 / vc=99999, exact SHA-256, 0 running processes]`).
* **Deep stability:** **`0` crashes** (`FATAL = 0`, `native = 0`) · **`0` `privapp` errors** (privileged permissions for Launcher, Dialer/InCallUI/Messages, Security Center, and Package Installer all `granted=true`) · **`0` tombstones** · **`0` ANRs** · **`0` OOM / kernel panics** · **`0` active wakelocks** (`Wake Locks: size=0`).
* **CPU, RAM, ZRAM, I/O & display:**
  * **RAM (`11.03 GB` usable):** **`7.64 GB` available (`MemAvailable`)** (`2.45 GB` free + `4.72 GB` cached).
  * **ZRAM (`12 GB [lz4]`, `extm = 0`, `swappiness = 100`, `page-cluster = 3` — 100 % stock):** **`888 MB` used** compressed into **`271 MB` physical** (**`3.27×`** ratio) · **`11.13 GB` free**.
  * **EVONIX 4.6.1 kernel untouched:** UFS **`sdc [cpq] / sda-sdb [adios]`** · TCP **`bbr`** · CPU **`schedutil`** (3 clusters).
  * **Display:** `1220×2712` **active at `120.00 Hz`** (`30 / 60 / 90 / 120 Hz`).
* **Debloat integrity, UI mods & native Xiaomi telephony:**
  * **`130 / 130` packages removed (`0` resurrected)** *(`126` via debloat including optional GetApps `com.xiaomi.mipicks` removed after updating `XMSF` to `6.2.67-G` + `4` Google telephony/overlay packages replaced by the Xiaomi module)* · **`2 / 2` MTK voice services disabled**.
  * `privacy_status_msa = 0`, `miui_updater_enable = 0`, `ota_disable_automatic_update = 1`, `traced = stopped`, `traced_probes = stopped`, `power_center_5g_save_mode = 0`, `preferred_network_mode = 33,33`.
  * **Active launcher & UI mods:** **`HOME = com.miui.home`** (`RELEASE-8.01.02.9258-261013-11132207-R`, `ro.miui.product.home = com.miui.home`, `/product/priv-app/MiLauncherGlobal` hidden via whiteout, `HyperLauncherExt 3.9` active) · **`Security Center`** (`13.8.0-261020.0.1`) · **`SystemUI Plugin`** (`18.3.2.34.0`) · **`Package Installer`** (`17-15544436`, `targetSdk 37`).
  * **Telephony & core components:** **`DIALER = com.android.contacts`** (`18.30.00.75`), **`InCallUI`** (`40.01.64`), **`SMS = com.android.mms`** (`18.0.0.54-gl`), **`CallRecorderService`** (`com.mediatek.callrecorder`), `IME = Gboard`, `WebView = 150.0.7871.181`.
  * **ART `speed` compilation completed (`0` failures):** **`16 / 16`** core apps with DEX (`18 / 18` processed; Rust/Flutter `com.miui.home` and `com.miui.gallery` without DEX) + **`38 / 38`** user apps with DEX (`40 / 40` processed; `2` DEX-less helper packages) verified in **`arm64: [status=speed]`**.
* **Additional verification on HyperOS 4.0.2.0 Global (`OS4.0.2.0.XOJMIXM`, `rodin_global`):**
  * **Confirmed compatibility:** `6.6.144-EVONIX-HOS-V4.6.1`, KernelSU Next `v3.4.2`, Hybrid Mount `6.2.6`, `SELinux Enforcing`, `hyperos.rustruntime.v5`, launcher platform signature/runtime, and all custom HyperOS 4 modules (`Visual Unlock v2.0.1` with configurable `5/8` WebUI active, `90Hz Unlock v1.0`, `5 Notification Icons v1.0`, `Sorry Google Placeholders v1.0`, `Official Launcher v1.0`, and `Rust Launcher Mod v1.4 POCO Fix`).
  * **Debloat, native telephony, privacy & ART:** **`0` resurrected packages** from the full cleanup *(including `com.miui.virtualsim`, `GetApps` after updating `XMSF 6.2.67-G` / `SecurityAdd 9.12.15` / `Gallery 5.4.3.12` / `MediaEditor 2.10.43`, and `com.miui.global.packageinstaller` removed while keeping `NewUI Package Installer V3`)*, **`2` MTK voice services disabled**, **`9/9` global settings + `traced`/`misight` stopped + `block_pai_hos4.sh` in `service.d`**, **native Xiaomi telephony restored without any KSU module** (`DIALER=com.android.contacts`, `InCallUI 40.01.63`, `SMS=com.android.mms`, `CallRecorderService`), **`uBlockDNS` (`DoT`)**, **Advertising ID deleted**, **`HMA-OSS` configured (`config.json`)**, **`extm=0`**, **USB/ADB security (`1/1/1`)**, **`task_stack_view_layout_style=2` (Stacked Recents)**, and **ART `speed` verified (`18/18` core with DEX + `38/38` user apps with DEX out of `40`, `0` failures)**.
  * **Health & stability:** **`7.76–7.88 GB` available RAM**, **`10.60–10.99 GB` free ZRAM (`3.29–3.33×`)**, **`UFS sdc [cpq] / sda-sdb [adios]`**, **`120.00 Hz`**, **`0` crashes**, **`0` tombstones**, **`0` ANRs**, and **`0` `privapp` errors**.

---

## 5. How to Revert Changes & Restore Any Uninstalled App

> [!TIP]
> All restore actions (including an **automatic numbered selector** for `/product/data-app/` apps), re-enabling MediaTek services, resetting ART, and reverting tweaks are built into **options `7` and `8` of [HyperOS4_Menu.bat](HyperOS4_Menu.bat)** ([00_menu_hos4_eea_evonix.ps1](scripts/00_menu_hos4_eea_evonix.ps1)).

### 5.1. Restore Any Uninstalled App

Depending on the package type removed, use the matching method *(no ROM reflash or data loss required)*:

1. **System apps & services (Section `1.3`, removed via `pm uninstall --user 0`):**
   ```powershell
   adb shell cmd package install-existing <package.name>
   ```
   *Examples:* `adb shell cmd package install-existing com.xiaomi.aicr` · `adb shell cmd package install-existing com.google.android.calendar`
   *(If you uninstall `Xiaomi_Dialer_InCallUI_Messages_HOS4_EEA.zip` `v1.2-HOS4` in KernelSU Next, it automatically restores `com.google.android.dialer`, `com.google.android.apps.messaging`, `com.google.android.contacts`, and `com.android.phone.cust.overlay.miui` on reboot; if you only disable it temporarily, you can restore them manually via `cmd package install-existing`.)*

2. **Preinstalled apps in `/product/data-app/` (Section `1.2`, such as Compass, Scanner, Notes, Weather, Mi Remote, ShareMe, Google News, etc.):**
   Their original signed APKs remain stored inside `/product/data-app/` on the ROM:
   ```powershell
   # 1. List original APK folders available on the ROM:
   adb shell "su -c 'ls /product/data-app/'"

   # 2. Check the exact .apk filename inside the chosen folder (example: Compass):
   adb shell "su -c 'ls /product/data-app/MIUICompassGlobal/'"

   # 3. Restore by installing the original APK and cleaning up the temp copy:
   adb shell "su -c 'cp /product/data-app/MIUICompassGlobal/MIUICompassGlobal.apk /data/local/tmp/app.apk && chmod 644 /data/local/tmp/app.apk && pm install /data/local/tmp/app.apk && rm -f /data/local/tmp/app.apk'"
   ```
   *(Replace `MIUICompassGlobal/MIUICompassGlobal.apk` with any other available app, e.g., `MiuiScanner/MiuiScanner.apk` for Scanner or `GoogleNews_arm64_xxhdpi/GoogleNews_arm64_xxhdpi.apk` for Google News.)*

3. **Commercial / third-party apps (Section `1.2`, such as Netflix, Spotify, Facebook, TikTok, etc.):**
   Reinstall clean, updated versions directly from **Google Play Store**.

4. **Re-enable the 2 disabled MediaTek voice services:**
   ```powershell
   adb shell "su -c 'pm enable com.mediatek.voicecommand && pm enable com.mediatek.voiceunlock'"
   ```

### 5.2. Revert Tweaks, Modules & ART Compilation

* **Revert system, 5G, PAI guard & Extra Clean guard tweaks (`traced`, `misight`, 5G saver, `block_pai_hos4.sh`, `hos4_extra_clean_persist.sh`, `AdServices` & markers):** run **[02_revertir_optimizaciones_hos4_eea.ps1](scripts/02_revertir_optimizaciones_hos4_eea.ps1)** and reboot *(to also revert `MIS`, Antivirus, `XMSF`, Group 2C/`ARCore`, `SecurityCenter` providers, and AdGuard DNS, use menu **option `E -> 8`** or `-OnlyRevertExtraClean`)*.
* **Disable or remove any KSU module:** from **KernelSU Next → Modules** and reboot.
* **Reset ART compilation for an app (returns to standard Android profile):**
  ```powershell
  adb shell "su -c 'cmd package compile --reset <package.name>'"
  ```

---

## Credits & Acknowledgements

* Special thanks to **[NEESCHAL-3](https://github.com/NEESCHAL-3)** for his great work on the **[EVONIX Kernel](https://github.com/NEESCHAL-3/EVONIX-Kernel/)** ([`EVONIX-V4.6.1-HyperOS-KSU-SUSFS-rodin.zip`](https://github.com/NEESCHAL-3/EVONIX-Kernel/releases/download/v4.6.1/EVONIX-V4.6.1-HyperOS-KSU-SUSFS-rodin.zip)) and the **OrangeFox recovery for POCO X7 Pro (`rodin`)** ([GitHub repository](https://github.com/NEESCHAL-3/OrangeFox-rodin-source/) · [HyperOS 4 build on Telegram](https://t.me/PocoX7ProNepalChat/93841)). You can explore all of his projects and releases on GitHub: **[github.com/NEESCHAL-3](https://github.com/NEESCHAL-3)**.
* Thanks as well to the open-source root, module, and mod developers behind the stack used in this setup: **[KernelSU Next](https://github.com/KernelSU-Next/KernelSU-Next)**, **[Hybrid Mount](https://github.com/Hybrid-Mount/meta-hybrid_mount)** (`Hybrid-Mount`), **[Zygisk Next](https://github.com/Dr-TSNG/ZygiskNext)** (`Dr-TSNG` / LSPosed Developers), **[SUSFS-FOR-KERNELSU](https://github.com/sidex15/susfs4ksu-module)** (`sidex15` & `simonpunk`), **[HMA-OSS](https://github.com/frknkrc44/HMA-OSS/)** (`frknkrc44`), **[Mods Center](https://gitlab.com/mods-center)** ([Telegram](https://t.me/kashis_cringey_stuffs) — `DisableApkVerification` and HyperOS 4 UI mods), and **[`rushiranpise/sorry-google`](https://github.com/rushiranpise/sorry-google)** (`v6.7` empty placeholder APKs for `verifier`, `safetycore`, and `contactkeys`).
