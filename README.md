> 🌐 **Español** | [English](README.en.md)

# Guía Completa de Configuración, Limpieza, Módulos y Auditoría — HyperOS 4 Global (`OS4.0.2.0.XOJMIXM`) / EEA (`OS4.0.1.0.XOJEUXM`) + Kernel EVONIX 4.6.1 en POCO X7 Pro (`rodin`)

**Detalles del dispositivo y entorno donde ha sido testeada esta guía**

| Campo | Entorno de pruebas verificado |
|---|---|
| **Dispositivo / Código** | POCO X7 Pro (`rodin_global` / `rodin_eea` · `2412DPC0AG`) |
| **ROM Base** | **HyperOS 4 Global — `OS4.0.2.0.XOJMIXM`** y **HyperOS 4 EEA — `OS4.0.1.0.XOJEUXM`** (Android 17 · SDK 37 · Parche `2026-11-01`) |
| **Kernel / Seguridad** | **[`6.6.144-EVONIX-HOS-V4.6.1`](https://github.com/NEESCHAL-3/EVONIX-Kernel/)** ([`EVONIX-V4.6.1-HyperOS-KSU-SUSFS-rodin.zip`](https://github.com/NEESCHAL-3/EVONIX-Kernel/releases/download/v4.6.1/EVONIX-V4.6.1-HyperOS-KSU-SUSFS-rodin.zip)) · **SELinux `Enforcing`** · `verifiedboot = green` · `flash_locked = 1` *(con ocultación activa; sin ocultación en bootloader desbloqueado Android reporta `orange` / `0`)* · UFS `sdc [cpq] / sda-sdb [adios]` · TCP `bbr` · CPU `schedutil` |
| **Root / Módulos KSU** | **[KernelSU Next](https://github.com/KernelSU-Next/KernelSU-Next)** (`com.rifsxd.ksunext`, `v3.4.2`, `u:r:ksu:s0`) · **Stack limpio AOSP activo (`7` módulos, sin `DisableApkVerification`):** `Hybrid Mount 6.2.6`, `Zygisk Next 1.5.3`, `SUSFS v2.4.0-R28`, `HMA-OSS oss-179`, **`Sorry Google Placeholders v1.1 + Anti-PAI`**, **`OptiHyperOS v2.3`** y **`Official Launcher v1.1`** (`8.01.03.1383`) · *Catálogo completo verificado: **`16` módulos** (`8` propios en [POCO-X7-Pro-HyperOS4-KSU-Modules](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules) + mods de interfaz opcionales; elige solo un módulo de launcher)* |
| **Red / 5G y Telefonía** | `ro.vendor.radio.5g = 3` (5G NSA+SA) · `preferred_network_mode = 33,33` / `32,32` · `power_center_5g_save_mode = 0` · **DNS Privado DoT (`dns.adguard-dns.com`)** · **Teléfono, InCallUI y Mensajes nativos de Xiaomi activos** con `CallRecorderService` *(restaurados nativamente vía **opción `T`** en Global `XOJMIXM` sin módulo KSU, o vía módulo KSU en EEA `XOJEUXM`)* |
| **Resultados verificados en vivo** | **Global `4.0.2.0` (`v1.5` + stack limpio `7` módulos) & EEA `4.0.1.0`:** hasta **`130` paquetes retirados** + **`2` servicios MTK de voz deshabilitados**, **Grupo 1/2A/2B/2C** (`6` daemons de logs detenidos, `8/8` kill switches `AdServices` en `persistent`, `6` apps opcionales + **`ARCore` bloqueado** con guardia de arranque, **PAI eliminado vía whiteout** en `SorryGoogle v1.1`), **`0` resucitados**, **`0` errores `privapp`**, `traced` y `misight` detenidos, **`HOME = com.miui.home` (`801031383`)**, **ART `speed` verificado**, **`7.57–7.88 GB` RAM disponibles**, **ZRAM `3.72×` (`OptiHyperOS v2.3`)**, **`120.00 Hz`**, **`0` crashes**, **`0` tombstones**, **`0` ANRs**, **`0` OOM/panics** y **`0` wakelocks activos**. |

---

## 0. Orden exacto de instalación y configuración (paso a paso)

Sigue este orden exacto desde una instalación limpia de **HyperOS 4 Global (`OS4.0.2.0.XOJMIXM`)** o **HyperOS 4 EEA (`OS4.0.1.0.XOJEUXM`)** para reproducir el entorno sin errores ni conflictos:

> **Requisitos en PC:** Windows con **PowerShell** y **`ADB` / `Fastboot`** ([Android Platform-Tools](https://developer.android.com/tools/releases/platform-tools)) disponible en el `PATH`. Para instalarlo y agregarlo automáticamente al `PATH` desde PowerShell, ejecuta:
> ```powershell
> winget install Google.PlatformTools
> ```
> *(Cierra y vuelve a abrir PowerShell al terminar para que el nuevo `PATH` surta efecto. Los scripts verifican automáticamente la conexión ADB y el permiso root de `Shell` antes de aplicar cambios.)*

1. **Instalar HyperOS 4 (`OS4.0.2.0.XOJMIXM` Global o `OS4.0.1.0.XOJEUXM` EEA) limpia y completar el primer arranque:**
   * Desde HyperOS 3 / 4 vía actualizador oficial (Mi Pilot / OTA pública) o flasheando la Fastboot ROM oficial `.tgz` con Mi Flash Tool en modo **`clean all`** *(**NUNCA** `clean all and lock`)*.
   * Una vez iniciado en HyperOS 4 (`OS4.0.2.0.XOJMIXM` u `OS4.0.1.0.XOJEUXM`), realiza **Restablecer de fábrica** desde *Ajustes → Acerca del teléfono → Restaurar de fábrica* (con el recovery stock de Android 17) y completa el asistente inicial hasta llegar al escritorio.
2. **Flashear el [Kernel EVONIX 4.6.1](https://github.com/NEESCHAL-3/EVONIX-Kernel/) ([`EVONIX-V4.6.1-HyperOS-KSU-SUSFS-rodin.zip`](https://github.com/NEESCHAL-3/EVONIX-Kernel/releases/download/v4.6.1/EVONIX-V4.6.1-HyperOS-KSU-SUSFS-rodin.zip)):**
   * Compatible oficialmente con **HyperOS 4 / Android 17** manteniendo la base Linux `6.6.144` Android GKI (`adios`, `bbr`, `schedutil`, KernelSU Next `v3.4.2` y SUSFS `v2.4.0`).
   * Si usas el paquete AnyKernel3 `.zip`, entra a **Fastboot** y flashea el **[OrangeFox específico para HyperOS 4 (Telegram)](https://t.me/RodinNepal/93841)** en `vendor_boot` *(build para HyperOS 4 publicado por [NEESCHAL-3](https://github.com/NEESCHAL-3) en Telegram; repositorio fuente y otros releases en [GitHub — OrangeFox-rodin-source](https://github.com/NEESCHAL-3/OrangeFox-rodin-source/))* en dos comandos separados:
     1. `fastboot flash vendor_boot <ofox_hos4>.img`
     2. `fastboot reboot` — **ni bien ejecutes este comando, mantén presionada la tecla Volumen Arriba (`Vol +`)** hasta que aparezca el logo de OrangeFox.
   * Una vez en OrangeFox, instala el `.zip` de EVONIX 4.6.1 *(sin Format Data ni wipes)* y reinicia al sistema.
3. **Instalar el gestor [KernelSU Next](https://github.com/KernelSU-Next/KernelSU-Next) (`v3.4.2`):**
   * Instala el APK (`com.rifsxd.ksunext`), ábrelo y confirma que detecta el kernel EVONIX 4.6.1 correctamente.
4. **Activar la depuración ADB en el teléfono:**
   * Ir a *Ajustes → Acerca del teléfono* (tocar 7 veces en *Versión de OS*) → *Ajustes adicionales → Opciones de desarrollador* y activar **Depuración USB**, **Instalar vía USB** y **Depuración USB (Ajustes de seguridad)** *(si Xiaomi pide Cuenta Mi o SIM para activar estas dos últimas, primero concede root a `Shell` en el paso `5` y luego usa la **opción `U`** del menú / `-OnlyEnableAdbUsbSecurity` para activarlas por root)*.
5. **Habilitar acceso root para `Shell` (ADB) en KernelSU Next:**
   * Abrir **KernelSU Next → Superusuario**, buscar **`Shell`** (`com.android.shell`, UID `2000`) y activar su permiso de superusuario *(sin esto, los scripts vía `adb shell su -c ...` no podrán ejecutarse; tras activarlo, puedes lanzar la **opción `U`** del menú si te faltaba activar **Instalar vía USB**)*.
6. **Ejecutar la limpieza profunda inicial, Telefonía Xiaomi (Global) y Limpieza Extra Avanzada (`E`), y reiniciar:**
   * Abre **[HyperOS4_Menu.bat](HyperOS4_Menu.bat)** y elige la **opción `1`** *(o `.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -SkipArtCompile`)* **antes** de instalar tus apps personales.
   * Esto limpia `129` paquetes (`31` en `/cust` y `/product/data-app/` + `89` sistema base + `9` específicos HOS 4; el menú te preguntará aparte si deseas conservar o eliminar **GetApps** `com.xiaomi.mipicks` por si lo usas primero para actualizar apps del sistema como `XMSF`), deshabilita los `2` servicios MTK de voz y aplica las revocaciones globales de telemetría (`privacy_status_msa`, `upload_log_pref`, `multi_cb`, `send_action_app_error`, `wifi/ble_scan_always_enabled`) + `traced = 0` + `misight = 0` + `power_center_5g_save_mode = 0` *(sin tocar kernel ni telefonía Google)*.
   * *(Opcional — SOLO Global `XOJMIXM`, NO EEA)* Ejecuta la **opción `T`** (`-OnlySwitchXiaomiTelephonyGlobal`) para restaurar Teléfono/InCallUI/Mensajes nativos de Xiaomi con grabadora de llamadas desde `/product/priv-app/` y retirar las 4 apps de Google *(en EEA se hace en el paso `7` vía módulo KSU)*.
   * *(Opcional, tras actualizar apps del sistema en GetApps)* Ejecuta la **opción `G`** (`-OnlyRemoveGetApps`) para retirar GetApps.
   * *(Recomendado — enfoque limpio tipo AOSP sin anuncios ni telemetría)* Abre la **opción `E`** y ejecuta **`E -> 7`** *(o de forma selectiva **`E -> 2`** a **`E -> 6`**)* para aplicar **Grupo 1 ampliado** (`ad_aaid`, `activity_starts_logging_enabled=0`, `MIS`, `6` daemons de logs incluyendo `mobile_log_d` y `vendor.mbrain-default`, `8/8` kill switches de Google `AdServices` en `persistent` y `7` providers de `SecurityCenter`), **Grupo 2A** (pareja Antivirus), **Grupo 2B** (pareja Mi Push: `XMSFKeeper` → `XMSF`), **Grupo 2C** (`6` apps opcionales + **`ARCore` deshabilitado** con guardia anti-reactivación, manteniendo Google App y Gemini intactos) y **DNS Privado DoT** (`dns.adguard-dns.com`). **Reinicia el equipo** al finalizar.
7. **Configurar KernelSU Next e instalar tu stack de módulos KSU (enfoque limpio recomendado o catálogo completo):**
   * Sigue el orden exacto en la **[sección `2`](#2-stack-de-módulos-kernelsu-next-en-hyperos-4-enfoque-limpio-y-catálogo-de-16-módulos)** *(y su guía rápida en la **[sección `2.1`](#21-guía-rápida-para-instalar-módulos-y-mods-en-kernelsu-next-opcional)**)*.
   * **Stack limpio AOSP recomendado (el usado en vivo en Global `OS4.0.2.0.XOJMIXM`, `7` módulos, *sin* `DisableApkVerification`):** desactiva **«Desmontar módulos por defecto»**, instala **Hybrid Mount `6.2.6`**, `Zygisk Next 1.5.3`, `SUSFS v2.4.0-R28`, `HMA-OSS oss-179`, **`Sorry Google Placeholders v1.1 + Anti-PAI`**, **`OptiHyperOS AOSP Efficiency v2.3`** y **`Official Launcher for POCO v1.1`** (`8.01.03.1383`).
   * **Extras opcionales** en **[POCO-X7-Pro-HyperOS4-KSU-Modules](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules)**: `Xiaomi Dialer/InCallUI/Messages v1.2-HOS4` *(para EEA)*, `Flagship Visual Unlock v2.0.1`, `90Hz Refresh Rate Unlock v1.0`, `5 Notification Icons v1.0` y mods de interfaz de terceros *(que sí requieren `DisableApkVerification`)*.
8. **Ajustes manuales finales de privacidad y memoria:**
   * En tu cuenta Google: *Ajustes → Google → Todos los servicios → **Uso y diagnóstico*** (**desactivar**) y *Ajustes → Google → Todos los servicios → **Anuncios → Eliminar ID de publicidad***.
   * Verifica que **Extensión de memoria** esté desactivada (`persist.miui.extm.enable = 0`).
9. **Instalar tus apps personales y compilar ART `speed` al final:**
   * Cuando todo tu entorno definitivo esté instalado, ejecuta la **opción `5`** de **[HyperOS4_Menu.bat](HyperOS4_Menu.bat)** *(o `.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -OnlyArtCompile -CompileUserApps`)* para compilar todas las apps core + apps de usuario a **ART `speed`** sin volver a desinstalar nada.

> [!TIP]
> **¿Qué apps de sistema actualizar en GetApps (y cuáles NO si usas mods KSU)?**
> * **Sí conviene actualizar:** **Marco de servicios de Xiaomi** (`com.xiaomi.xmsf` — notificaciones push `Mi Push`), **Complemento de servicio del sistema** (`com.miui.securityadd` — Game Turbo, barra lateral y ventanas flotantes; *no* es reemplazado por `Modded Security Center`), y utilidades conservadas sin mod (**Galería**, **Editor de Galería**, **Calculadora**, **Reloj**, **Grabador de pantalla**, **Grabadora**, **Calendario Xiaomi**, **Archivos**, **Temas**). *(Luego, si no usas GetApps a diario, puedes retirarlo con la **opción `G`** de `HyperOS4_Menu.bat` / `-OnlyRemoveGetApps` o con `adb shell pm uninstall --user 0 com.xiaomi.mipicks`.)*
> * **NO actualizar si usas los mods de interfaz KSU (sección `2`):** **Seguridad** (`com.miui.securitycenter` — pisa `Modded Security Center`), **Complemento de la interfaz del sistema** (`miui.systemui.plugin` — pisa `FreeStyle Control Centre Mod`), **Launcher del sistema / POCO Launcher** (`com.miui.home` / `com.mi.android.globallauncher` — pisa `HyperOS 4 Launcher Mod`) e **Instalador de paquetes** (`com.google.android.packageinstaller` / `com.miui.global.packageinstaller` — pisa `NewUI Package Installer V3`). Si actualizaste alguna por error, revierte al APK del módulo con `adb shell pm uninstall-system-updates <paquete>`.

---

## Estructura del repositorio

```text
POCO-X7-Pro-HyperOS4-Debloat-Optimize/
├── README.md                                             # Esta guía completa en español (paso a paso, paquetes, enlaces y auditoría)
├── README.en.md                                          # Complete guide in English
├── HyperOS4_Menu.bat                                     # Doble clic en Windows: pregunta idioma (ES/EN) y abre el menú interactivo
└── scripts/
    ├── 00_menu_hos4_eea_evonix.ps1                       # Menú interactivo bilingüe ES/EN (opciones 1–9, T, G, U, P, D, R, L y ENTER para volver)
    ├── 01_limpieza_y_optimizacion_hos4_eea_evonix.ps1    # Limpieza (129 pkgs + GetApps opcional) + Fix Launcher POCO + ajustes + ART speed (ES/EN)
    └── 02_revertir_optimizaciones_hos4_eea.ps1           # Revierte los ajustes de sistema (traced, misight), 5G y PAI (sección 3) a valores stock (ES/EN)
```

> [!TIP]
> **Descarga rápida (solo extraer y usar):** descarga **`POCO-X7-Pro-HyperOS4-Debloat-Optimize-Scripts_v1.5.1.zip`** desde **[GitHub Releases](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-Debloat-Optimize/releases/latest)**, extráelo en cualquier carpeta y haz doble clic en **`HyperOS4_Menu.bat`**.

> [!NOTE]
> Este repositorio incluye únicamente la guía y los scripts. Los **8 módulos KSU propios** creados para esta guía (`Xiaomi Dialer/InCallUI/Messages`, `HyperOS 4 Flagship Visual Unlock`, `HyperOS 4 90Hz Refresh Rate Unlock`, `HyperOS 4 5 Notification Icons`, `HyperOS 4 Sorry Google Placeholders v1.1 + Anti-PAI`, `HyperOS 4 Official Launcher for POCO v1.1`, `HyperOS 4 Launcher Mod [POCO Fix]` y **`HyperOS 4 OptiHyperOS AOSP Efficiency v2.3`**) están alojados en su repositorio dedicado **[POCO-X7-Pro-HyperOS4-KSU-Modules](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules)** (archivos sin comprimir + changelogs en el repo y `.zip` listos para flashear en **[Releases](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases)**), y los binarios de terceros (kernel, gestor root y mods) se descargan desde sus enlaces oficiales indicados en la sección `0` y la sección `2`.

---

## 1. Limpieza profunda de apps (`129` base + `1` GetApps opcional = hasta `130` eliminadas por script + `2` deshabilitadas)

**Forma recomendada (menú interactivo bilingüe ES/EN):** haz doble clic en **[HyperOS4_Menu.bat](HyperOS4_Menu.bat)** *(al abrir te preguntará el idioma: `1) Español` / `2) English`; también puedes ejecutar `.\scripts\00_menu_hos4_eea_evonix.ps1 -Lang es` o `-Lang en` en PowerShell, o cambiar de idioma en vivo con la tecla `L`)*. Muestra el estado en vivo de ADB y Root, ordena las opciones siguiendo el flujo paso a paso, pide confirmación en operaciones destructivas *(incluida una pregunta dedicada para conservar o eliminar **GetApps**)* y vuelve automáticamente al menú principal al presionar `ENTER`.

Script CLI subyacente: **[01_limpieza_y_optimizacion_hos4_eea_evonix.ps1](scripts/01_limpieza_y_optimizacion_hos4_eea_evonix.ps1)**

> [!WARNING]
> **Lee antes de ejecutar la limpieza completa (opción `1`/`2`/`3` o script `01`):**
> * Ejecuta la limpieza completa **solo sobre una instalación limpia (antes de restaurar tus apps personales)**. Si ya instalaste apps como Facebook, TikTok, Spotify, Netflix, LinkedIn, WPS Office, Booking o Temu, el script las desinstalará salvo que las quites de la lista o uses la opción `5` (`-OnlyArtCompile`).
> * El script elimina **Google Chrome** y **Mi Browser** (quedarás sin navegador web hasta instalar el que prefieras desde Play Store), además de Gmail, Maps, YouTube, Google Fotos, Google News y Google Calendar *(se conserva **Calendario nativo de Xiaomi** `com.xiaomi.calendar`)*.
> * **GetApps (`com.xiaomi.mipicks`):** **se conserva por defecto** por si lo necesitas para actualizar tus apps del sistema; solo se elimina con confirmación explícita en el menú, pasando `-RemoveGetApps` en la limpieza inicial o más tarde por separado con la **opción `G`** (`-OnlyRemoveGetApps`).
> * **Telefonía de Google intacta en el script base:** la limpieza base (`1`/`2`/`3`) **NO elimina** Teléfono, Mensajes ni Contactos de Google. En **HyperOS 4 Global (`MI`, ej. `OS4.0.2.0.XOJMIXM` — SOLO Global, NO EEA)** puedes usar la **opción `T`** del menú (`-OnlySwitchXiaomiTelephonyGlobal`) para restaurar los APKs nativos de Xiaomi ya incluidos en `/product/priv-app/` y retirar las 4 apps de Google sin módulo KSU. En **HyperOS 4 EEA (`EU`)** usa el módulo opcional `Xiaomi_Dialer_InCallUI_Messages_HOS4_EEA.zip` (`v1.2-HOS4`, paso `7` / sección `2`).
> * **Kernel y multitarea intactos:** este script **no modifica** parámetros del kernel EVONIX ni de RAM/ZRAM/LMKD/multitarea.

```powershell
# Forma más fácil — abrir el menú interactivo visual (o doble clic en HyperOS4_Menu.bat):
.\scripts\00_menu_hos4_eea_evonix.ps1

# Uso directo por línea de comandos (avanzado, en orden cronológico):
# 1. Paso 6 — Limpieza inicial (129 apps + ajustes, conserva GetApps) SIN compilar ART todavía:
.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -SkipArtCompile

# 1B. Igual que arriba, eliminando también GetApps (com.xiaomi.mipicks):
.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -SkipArtCompile -RemoveGetApps

# 2. Paso 7 / Sección 2.1 (opcional, solo si instalaste HyperOS 4 Rust Launcher Mod en un POCO):
.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -OnlyFixRustLauncherPoco

# 2B. SOLO ROM Global (MI, ej. OS4.0.2.0.XOJMIXM — NO usar en EEA): restaurar Telefonia Xiaomi nativa y quitar Google:
.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -OnlySwitchXiaomiTelephonyGlobal

# 2C. Opcional (despues de actualizar XMSF/SecurityAdd/Galeria): eliminar solo GetApps sin tocar nada mas:
.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -OnlyRemoveGetApps

# 2D. Opcional: activar "Instalar via USB" y "Depuracion USB (Ajustes de seguridad)" via root:
.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -OnlyEnableAdbUsbSecurity

# 2E. Opcional (solo si usas NewUI Package Installer V3): eliminar instalador duplicado de Xiaomi:
.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -OnlyRemoveMiuiInstaller

# 2F. Opcional (Limpieza Extra Avanzada v1.5 - Grupos 1, 2A/2B/2C, AdServices, ARCore y DNS Privado):
.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -OnlyExtraCleanGroup1
.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -OnlyExtraCleanAntivirus
.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -OnlyExtraCleanXmsf
.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -OnlyExtraCleanOptApps
.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -OnlySetPrivateDns -PrivateDnsHost "dns.adguard-dns.com"
.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -OnlyExtraCleanAll
.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -OnlyRevertExtraClean

# 3. Paso 9 (al final, tras instalar todos tus módulos y apps personales — NO desinstala nada):
.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -OnlyArtCompile -CompileUserApps

# Otros parámetros opcionales disponibles (combinables entre sí):
#   -RemoveGetApps                   Elimina también GetApps (com.xiaomi.mipicks) durante la limpieza completa; por defecto se conserva
#   -SkipExtraHos4                   Omite los 9 paquetes adicionales de HOS4 EEA (conserva AICore, Android System Intelligence, Google Calendar, etc.)
#   -SkipArtCompile                  Omite la compilación ART speed de las apps core de sistema/interfaz
#   -CompileUserApps                 Compila también a ART speed todas las apps de usuario instaladas (-3)
#   -OnlyArtCompile                  Omite limpieza y ajustes; ejecuta únicamente la compilación ART speed
#   -OnlyFixRustLauncherPoco         Parchea hyperos_rust_launcher_mod para POCO (system.prop + whiteout MiLauncherGlobal + FINDER_ACCESS)
#   -OnlySwitchXiaomiTelephonyGlobal Restaura Contactos/InCallUI/Mensajes Xiaomi de /product y quita Google (SOLO ROM Global MI, NO EEA)
#   -OnlyRemoveGetApps               Elimina únicamente GetApps (com.xiaomi.mipicks) sin desinstalar nada más (opción G del menú)
#   -OnlyEnableAdbUsbSecurity        Activa por root Instalar vía USB + Depuración USB Ajustes de seguridad (opción U del menú)
#   -OnlyRemoveMiuiInstaller         Elimina com.miui.global.packageinstaller tras confirmar NewUI Package Installer V3 activo (opción P)
#   -OnlyExtraCleanGroup1            Grupo 1 ampliado: flags ads/APK/AAID, AdServices (8/8), MIS, 6 daemons logs y 7 providers (opción E -> 2)
#   -OnlyExtraCleanAntivirus         Grupo 2A: apaga 5 componentes AV (incluidos 2 JobServices) + GuardProvider (opción E -> 3)
#   -OnlyExtraCleanXmsf              Grupo 2B: apaga en orden XMSFKeeper -> XMSF + receivers push; Google FCM intacto (opción E -> 4)
#   -OnlyExtraCleanOptApps           Grupo 2C: deshabilita 6 apps opcionales + guardia anti-reactivación ARCore (opción E -> 5)
#   -OnlySetPrivateDns               Configura DNS Privado DoT con -PrivateDnsHost (defecto dns.adguard-dns.com o opportunistic) (opción E -> 6)
#   -PrivateDnsHost <host>           Hostname DoT (o opportunistic/auto/stock/off) para usar junto a -OnlySetPrivateDns
#   -OnlyExtraCleanAll               Aplica Grupo 1 + 2A + 2B + 2C con persistencia en reinicios (opción E -> 7)
#   -OnlyRevertExtraClean            Deshace TODA la Limpieza Extra en orden inverso seguro y quita service.d/marcadores (opción E -> 8)
#   -Lang <es|en>                    Idioma de salida en consola (es por defecto, en para ingles; disponible en scripts 00, 01 y 02)
#   -Serial <id>                     Especifica el dispositivo ADB si tienes más de uno conectado
```

#### 1.1.1. Limpieza Extra Avanzada — Opción `E` (`v1.5`, persistente y reversible)

Disponible en `HyperOS4_Menu.bat` como **opción `E` del Paso 1** (incluye submenú con **descripción detallada en `E -> 1`** y **reversión total en `E -> 8`**):

* **Grupo 1 (`-OnlyExtraCleanGroup1`, recomendado, 0 bucles):** fija `personalized_ad_enabled=0`, `upload_apk_enable=0`, elimina `global.ad_aaid` y fija `activity_starts_logging_enabled=0`; retira `com.xiaomi.mis` (servicio residual de Continuity/AICR con `ChargerReceiver`); detiene **`6` daemons de logs/analítica** (`bt_dump`, `wifi_dump` vía `persist.vendor.connsys.coredump.mode=0`, `emdlogger`, `charge_logger`, **`mobile_log_d`** vía `vendor.mtklog.enabled.mobile_log_d=0` y **`vendor.mbrain-default`**); aplica los **`8` kill switches de Google `AdServices` / Privacy Sandbox** (`device_config set_sync_disabled_for_tests persistent`); y deshabilita los **7 providers de anuncios/analítica/cloud backup** embebidos en `com.miui.securitycenter` (`AudienceNetworkContentProvider`, `MobileAdsInitializeProvider`, `PreloadInfoContentProvider`, `SdkInitProvider`, `.SystemAdContentProvider`, `MonthReportProvider` y `.cloudbackup.SettingsCloudBackupService`). **Cero `.activity.*` tocadas** (conserva Barra lateral, Hyper Island, Game Turbo, permisos y batería).
* **Grupo 2A (`-OnlyExtraCleanAntivirus`, pareja Antivirus sin bucles):** fija `upload_apk_enable=0`, desactiva primero los **5 componentes antivirus** en `SecurityCenter` (`GuardService`, `DialogService`, `UpdaterReceiver`, **`VirusAutoUpdateJobService`** y **`VirusScanJobService`**, cancelando además sus jobs pendientes `99` y `210620`), y luego deshabilita `com.miui.guardprovider` (`pm disable-user --user 0` + `am force-stop`).
* **Grupo 2B (`-OnlyExtraCleanXmsf`, pareja Mi Push anti-drenaje):** desinstala para el usuario 0 (**`pm uninstall --user 0`**) **primero** `com.xiaomi.xmsfkeeper` (al ser `PERSISTENT`, con `disable-user` Android igual levantaba un proceso vacío de ~134 MB en RAM), luego deshabilita `com.xiaomi.xmsf` (`+ force-stop`) y los receivers push de `SecurityCenter` (`PingReceiver`, `SecFirebaseMessagingService`). 100 % reversible vía `install-existing` en `E -> 8`. **Google FCM (WhatsApp, Telegram, Gmail, Play Store) sigue intacto.**
* **Grupo 2C (`-OnlyExtraCleanOptApps`, 6 apps opcionales + guardia ARCore):** deshabilita (`pm disable-user --user 0` + `am force-stop`) `com.google.android.setupwizard`, `com.miui.vsimcore`, `com.google.android.healthconnect.controller`, `com.google.android.health.connect.backuprestore`, `com.google.android.tts` y `com.google.ar.core` *(previo `pm clear`)*. **`com.google.ar.core` se DESHABILITA (no se desinstala)** para que Play Store no lo reinstale automáticamente; además el marcador `/data/adb/.hos4_disable_arcore` lo mantiene apagado en cada arranque. **Google App (`googlequicksearchbox`) y Gemini (`bard`) NO se tocan.**
* **DNS Privado DoT (`-OnlySetPrivateDns`, opción `E -> 6`):** configura `dns.adguard-dns.com`, un hostname DoT personalizado (NextDNS / uBlockDNS) o restaura el modo automático stock (`opportunistic`). Bloquea anuncios y rastreadores a nivel de sistema con `0 %` consumo extra.
* **Persistencia en reinicios:** los paquetes y sub-componentes son nativamente persistentes en Android; los daemons, flags, kill switches `AdServices` y la guardia ARCore se mantienen mediante `/data/adb/service.d/hos4_extra_clean_persist.sh` junto a los marcadores `/data/adb/.hos4_extra_g1` y `/data/adb/.hos4_disable_arcore` (**0 montajes en `/proc/mounts`, compatible con SUSFS**).
* **Elementos que NO se tocan intencionalmente:** `lbs_dbg_ext` (GPS), `netdiag`, `miteelog` (TEE), `getdump_hal`, `aee_aed*`, `com.xiaomi.ugd` (stub GPU sin código), `com.miui.powerinsight` (enlazado por `system_server`), `com.xiaomi.joyose`, `com.xiaomi.account` (0 MB sin sesión), `com.xiaomi.finddevice` (bootloop), `BeautyService` (motor de Barra lateral/Game Turbo), Google App y Gemini.

### 1.1. Revocaciones previas, telemetría global y bloqueo OTA (`9` ajustes)

| Comando / Ajuste aplicado | Valor | Qué hace y por qué se aplica |
|---|---|---|
| `settings put secure privacy_status_com.miui.msa.global 0` | `0` | Revoca la autorización de **MIUI System Ads (MSA)** antes de desinstalarlo, evitando que el sistema intente solicitar anuncios o registrar consentimiento activo. |
| `settings put secure upload_log_pref 0` + `upload_debug_log_pref 0` | `0` | Desactiva el *Programa de experiencia de usuario* y el envío automático de logs de diagnóstico de Xiaomi. |
| `settings put global multi_cb 0` | `0` | Desactiva *Uso y diagnóstico* de Google (envío de telemetría agregada del dispositivo). |
| `settings put global send_action_app_error 0` | `0` | Evita que Android prepare y envíe reportes automáticos ante cierres o errores de aplicaciones. |
| `settings put global wifi_scan_always_enabled 0` + `ble_scan_always_enabled 0` | `0` | Apaga el escaneo oculto continuo de redes Wi-Fi y balizas Bluetooth LE en segundo plano para ubicación incluso con las radios apagadas. |
| `settings put secure miui_updater_enable 0` | `0` | Desactiva las comprobaciones automáticas del actualizador OTA de Xiaomi. |
| `settings put global ota_disable_automatic_update 1` | `1` | Bloquea descargas/actualizaciones automáticas OTA en segundo plano (clave en teléfonos con root/kernel personalizado). |

*(Nota: a diferencia de HyperOS 3 Global, `com.miui.daemon` y `com.mediatek.duraspeed` ya no vienen preinstalados en HyperOS 4 EEA `OS4.0.1.0.XOJEUXM`.)*

---

### 1.2. Apps preinstaladas en `/cust` y `/product/data-app/` eliminadas (`31`)

*(Se eliminan en la limpieza inicial para partir de cero; las comerciales se reinstalan limpias desde Play Store y las de `/product/data-app/` se pueden restaurar sin flashear ROM siguiendo la sección `5.1`.)*

#### Juegos preinstalados (`9`)
| Nombre de la app | Nombre de paquete | Motivo |
|---|---|---|
| Block Juggle | `com.block.juggle` | Juego promocional preinstalado |
| Block Puzzle | `com.block.puzzle.game.hippo.mi` | Juego promocional preinstalado |
| Jewels Blast | `com.jewelsblast.ivygames.Adventure.free` | Juego promocional preinstalado |
| Eliminate Intruder 3D | `com.logame.eliminateintruder3d` | Juego promocional preinstalado |
| Tile Fun (Triple Crush) | `com.mintgames.triplecrush.tile.fun` | Juego promocional preinstalado |
| Word Trip | `com.mintgames.wordtrip` | Juego promocional preinstalado |
| Snake (NF) | `com.nf.snake` | Juego promocional preinstalado |
| Wood Blast | `com.ordinaryjoy.woodblast` | Juego promocional preinstalado |
| Bubble Shooter | `com.sukhavati.gotoplaying.bubble.BubbleShooter.mint` | Juego promocional preinstalado |

#### Apps comerciales preinstaladas (`9`)
| Nombre de la app | Nombre de paquete | Motivo |
|---|---|---|
| WPS Office | `cn.wps.moffice_eng` | Suite ofimática promocional preinstalada |
| WPS Office Lite (Xiaomi) | `cn.wps.xiaomi.abroad.lite` | Versión ligera promocional de WPS |
| Booking.com | `com.booking` | App comercial preinstalada |
| Temu | `com.einnovation.temu` | Tienda promocional preinstalada |
| LinkedIn | `com.linkedin.android` | App comercial preinstalada |
| Netflix | `com.netflix.mediaclient` | App comercial preinstalada |
| Spotify | `com.spotify.music` | App comercial preinstalada |
| Facebook | `com.facebook.katana` | Preinstalada de fábrica *(reinstalable limpia si la usas)* |
| TikTok | `com.zhiliaoapp.musically` | Preinstalada de fábrica *(reinstalable limpia si la usas)* |

#### Bloatware y utilidades en `/product/data-app/` (`13`)
| Nombre de la app | Nombre de paquete | Qué hace |
|---|---|---|
| POCO Community | `com.mi.global.pocobbs` | Foro/comunidad de POCO |
| Mi Store | `com.mi.global.shop` | Tienda online oficial de Xiaomi |
| Carrusel de fondos OS4 (Wallpaper Carousel) | `com.miui.android.fashiongallery` | Cambia fondos de bloqueo con noticias/anuncios (`MiGalleryLockScreenGlobalOs4`) |
| Mi Mover | `com.miui.huanji` | Migración inicial de datos entre teléfonos |
| Xiaomi Home | `com.xiaomi.smarthome` | Control de dispositivos domóticos Xiaomi |
| Mi Remote | `com.duokan.phone.remotecontroller` | Control remoto por infrarrojos |
| Brújula (Compass) | `com.miui.compass` | Utilidad de brújula |
| Notas (Mi Notes) | `com.miui.notes` | App de notas de Xiaomi |
| Clima (Weather) | `com.miui.weather2` | App del tiempo con contenido/sugerencias |
| ShareMe (Mi Drop) | `com.xiaomi.midrop` | Transferencia local de archivos Xiaomi |
| Escáner (Mi Scanner) | `com.xiaomi.scanner` | Escáner QR y documentos de Xiaomi |
| Google News *(EEA)* | `com.google.android.apps.magazines` | Lector de noticias de Google (`GoogleNews_arm64_xxhdpi`) |
| Mi Roaming / Virtual SIM *(Global)* | `com.miui.virtualsim` | SIM virtual / roaming internacional Xiaomi (`MIUIVirtualSim`) |

*(Se **conservan** en `/product/data-app/`: Editor de Galería `com.miui.mediaeditor`, Calculadora `com.miui.calculator`, Reloj `com.android.deskclock`, Grabador de pantalla `com.miui.screenrecorder`, Grabadora de voz `com.android.soundrecorder` y Calendario Xiaomi `com.xiaomi.calendar`.)*

---

### 1.3. Paquetes de sistema retirados por script (`98` base + `1` GetApps opcional = hasta `99`) y servicios MTK deshabilitados (`2`)

#### Anuncios, telemetría, auto-instaladores y tests de fábrica (`18`)
| Nombre de la app / servicio | Nombre de paquete | Qué hace |
|---|---|---|
| MIUI System Ads (MSA) | `com.miui.msa.global` | Motor de anuncios del sistema en apps Xiaomi *(consumía ~184 MB RAM en reposo)* |
| MIUI Analytics | `com.miui.analytics` | Recolección de analíticas y telemetría Xiaomi *(consumía ~148 MB RAM en reposo)* |
| MiSight Service | `com.miui.misightservice` | Telemetría y diagnóstico interno de sistema |
| MiuiAudioMonitor | `com.miui.audiomonitor` | Servicio de monitoreo y diagnóstico de audio en segundo plano con acceso a red |
| Informe de errores (Bug Report) | `com.miui.bugreport` | Captura y envío de reportes de fallos Xiaomi |
| Servicios y comentarios (Mi Service) | `com.miui.miservice` | Feedback y soporte Xiaomi en segundo plano |
| Asistente de apps de terceros | `com.miui.thirdappassistant` | Seguimiento/promoción de apps de terceros |
| CatchLog | `com.bsp.catchlog` | Capturador de logs de depuración de hardware |
| DebugLoggerUI | `com.debug.loggerui` | Interfaz de logs de ingeniería MediaTek |
| Rastreo del sistema (Traceur) | `com.android.traceur` | Grabación de trazas AOSP para desarrolladores |
| Diagnóstico del dispositivo | `com.android.devicediagnostics` | Pruebas de diagnóstico Android |
| ConfigurationClient (Kryten) | `com.wdstechnology.android.kryten` | Aprovisionamiento remoto OMA de operadoras |
| Play Auto Installs (PAI) | `android.autoinstalls.config.Xiaomi.model` | Lista que auto-instala bloatware vía Play Store |
| LocationEM2 | `com.mediatek.lbs.em2.ui` | Menú de pruebas de GPS de ingeniería MediaTek |
| MDMConfig | `com.mediatek.mdmconfig` | Diagnóstico de módem MediaTek |
| MDMLSample | `com.mediatek.mdmlsample` | Cliente de prueba de logs de módem MediaTek |
| ATMWifiMeta | `com.mediatek.atmwifimeta` | Test de fábrica Wi-Fi MediaTek |
| JVFactoryTest (Fingerprint) | `com.jiiov.fingerprint_factorytest` | Test de fábrica del sensor de huellas |

#### Bloatware, tiendas, nube y OTA de Xiaomi (`22` + `1` GetApps opcional por confirmación)
| Nombre de la app / servicio | Nombre de paquete | Qué hace |
|---|---|---|
| GetApps (Mi Picks) *(opcional)* | `com.xiaomi.mipicks` | Tienda oficial de Xiaomi *(**se conserva por defecto** por si la usas para actualizar apps del sistema; solo se elimina tras confirmación en el menú o con `-RemoveGetApps`)* |
| Actualizador del sistema (OTA) | `com.android.updater` | Buscador/descargador de actualizaciones OTA |
| Actualizador de apps de sistema | `com.xiaomi.discover` | Actualiza apps Xiaomi fuera de Play Store |
| App Finder / Búsqueda | `com.mi.appfinder` | Buscador global con sugerencias online |
| App Vault (Bóveda de apps) | `com.mi.globalminusscreen` | Pantalla izquierda del launcher con tarjetas/noticias |
| Mi Browser | `com.mi.globalbrowser` | Navegador web de Xiaomi con feed de noticias |
| Mi Fitness / Health Global | `com.mi.healthglobal` | Salud y seguimiento deportivo Xiaomi |
| Limpiador (Cleaner) | `com.miui.cleaner` | Limpiador de Xiaomi con motor CleanMaster/anuncios |
| Frases frecuentes | `com.miui.phrase` | Atajos de texto frecuentes MIUI |
| Mi Music | `com.miui.player` | Reproductor de música con streaming/anuncios |
| Mi Video | `com.miui.videoplayer` | Reproductor de video con feed online/anuncios |
| Bola flotante (Quick Ball) | `com.miui.touchassistant` | Menú circular flotante de accesos rápidos |
| Páginas Amarillas (Yellow Page) | `com.miui.yellowpage` | Directorio/identificador comercial MIUI |
| Notificaciones flotantes (Barrage) | `com.xiaomi.barrage` | Mensajes deslizantes sobre juegos |
| Game Center | `com.xiaomi.glgm` | Tienda/portal de juegos Xiaomi *(no es Game Turbo)* |
| Tencent Soter Service | `com.tencent.soter.soterserver` | Autenticación biométrica para pagos chinos (WeChat) |
| IFAA Service | `org.ifaa.aidl.manager` | Autenticación biométrica para pagos chinos (Alipay) |
| Copia de seguridad MIUI | `com.miui.backup` | Respaldo local propietario de Xiaomi |
| Xiaomi Cloud Backup | `com.miui.cloudbackup` | Copias automáticas en Xiaomi Cloud |
| Xiaomi Cloud | `com.miui.cloudservice` | Servicio principal de nube Xiaomi |
| Sincronización Mi Cloud | `com.miui.micloudsync` | Sincronización en segundo plano con Mi Cloud |
| Mi Cloud SDK | `com.xiaomi.micloud.sdk` | Librería cliente de Xiaomi Cloud |
| Servicio de activación SIM Xiaomi | `com.xiaomi.simactivate.service` | Envía SMS internacionales para activar SIM en Mi Cloud |

#### Servicios de Meta y Microsoft en sistema (`6`)
| Nombre de la app / servicio | Nombre de paquete | Qué hace |
|---|---|---|
| Meta App Installer | `com.facebook.system` | Instalador silencioso en segundo plano de apps Meta |
| Meta App Manager | `com.facebook.appmanager` | Actualizador en segundo plano fuera de Play Store |
| Meta Services | `com.facebook.services` | Servicios auxiliares persistentes de Meta |
| Enlace a Windows (AppManager) | `com.microsoft.appmanager` | Integración con PC Windows |
| Device Integration Service | `com.microsoft.deviceintegrationservice` | Servicio de vinculación con Windows |
| Cross-Device Service Broker | `com.microsoftsdk.crossdeviceservicebroker` | Puente multidispositivo Microsoft |

#### Interconectividad / Cross-Device Xiaomi (`6`)
| Nombre de la app / servicio | Nombre de paquete | Qué hace |
|---|---|---|
| Mi Connect Service | `com.xiaomi.mi_connect_service` | Descubrimiento y conexión con tablets/PC Xiaomi |
| MiLink Service | `com.milink.service` | Proyección inalámbrica y transferencia MiLink |
| Interconectividad (Lyra SDK) | `com.xiaomi.continuity.sdkapp` | Continuidad de apps entre dispositivos Xiaomi |
| Xiaomi Mirror / Proyección | `com.xiaomi.mirror` | Duplicación de pantalla hacia PC/tablet Xiaomi |
| AutoUI Extension | `com.miui.autoui.ext` | Adaptación de ventanas en modo tablet/proyección |
| Mi Share | `com.miui.mishare.connectivity` | Envío rápido Wi-Fi Direct entre Xiaomi/Oppo/Vivo |

#### HyperAI prescindible (`4`)
| Nombre de la app / servicio | Nombre de paquete | Qué hace |
|---|---|---|
| HyperAI Service | `com.xiaomi.aiservice` | Servicio de asistencia IA en segundo plano |
| AI Vision | `com.xiaomi.aiasst.vision` | Reconocimiento visual IA de Xiaomi |
| Mi AON Service | `com.xiaomi.aon` | Detección continua de mirada/presencia con cámara frontal |
| MIUI AICR | `com.xiaomi.aicr` | Motor IA local de detección de capas *(consumía ~181 MB RAM en reposo; si editas un fondo por capas y se queda en «Detectando capas», se restaura con `cmd package install-existing com.xiaomi.aicr`)* |

#### AOSP, impresión y accesibilidad no usada (`10`)
| Nombre de la app / servicio | Nombre de paquete | Qué hace |
|---|---|---|
| Servicio de impresión predeterminado | `com.android.bips` | Impresión Wi-Fi integrada AOSP |
| Cola de impresión (Print Spooler) | `com.android.printspooler` | Gestor de trabajos de impresión |
| Recomendación de impresión Google | `com.google.android.printservice.recommendation` | Sugerencias de plugins de impresoras |
| Salvapantallas básicos | `com.android.dreams.basic` | Protectores de pantalla al cargar |
| Salvapantallas de fotos | `com.android.dreams.phototable` | Collage de fotos en reposo |
| Android Easter Egg | `com.android.egg` | Minijuego oculto de versión Android |
| Proveedor de marcadores | `com.android.bookmarkprovider` | Marcadores legacy AOSP |
| Marcadores de socios | `com.android.providers.partnerbookmarks` | Marcadores predefinidos por fabricante/operador |
| TalkBack | `com.google.android.marvin.talkback` | Lector de pantalla por voz para accesibilidad |
| Accesibilidad con interruptores | `com.google.android.accessibility.switchaccess` | Control del teléfono mediante interruptores externos |

#### Telemetría y apps opcionales de Google (`23`)
| Nombre de la app / servicio | Nombre de paquete | Qué hace |
|---|---|---|
| AdServices API | `com.google.android.adservices.api` | Privacy Sandbox / segmentación publicitaria |
| Mainline AdServices | `com.google.mainline.adservices` | Módulo Mainline de anuncios Android |
| Mainline Telemetry | `com.google.mainline.telemetry` | Telemetría de módulos Mainline |
| Comentarios de Google (Feedback) | `com.google.android.feedback` | Envío de informes de error a Google |
| Historial de ubicaciones | `com.google.android.gms.location.history` | Registro continuo de ubicaciones Google |
| Google Partner Setup | `com.google.android.partnersetup` | Configuración inicial de socios/OEM |
| Restauración de datos Google | `com.google.android.apps.restore` | Migración inicial desde otro Android/iPhone |
| Bienestar digital | `com.google.android.apps.wellbeing` | Contador de tiempo en pantalla en segundo plano |
| Seguridad personal | `com.google.android.apps.safetyhub` | Detección de accidentes y emergencias Google |
| Cross-Device Services | `com.google.ambient.streaming` | Transmisión de apps entre dispositivos Google |
| OK Google Enrollment | `com.android.hotwordenrollment.okgoogle` | Entrenamiento de escucha continua «OK Google» |
| Hey Google Enrollment | `com.android.hotwordenrollment.xgoogle` | Entrenamiento de escucha continua «Hey Google» |
| Google Chrome | `com.android.chrome` | Navegador Chrome *(WebView `150.0.7871.181` permanece intacto)* |
| YouTube | `com.google.android.youtube` | App oficial *(opcional; reinstalable desde Play Store)* |
| YouTube Music | `com.google.android.apps.youtube.music` | App oficial *(opcional; reinstalable desde Play Store)* |
| Google Fotos | `com.google.android.apps.photos` | Nube/galería Google *(se conserva Galería nativa de Xiaomi)* |
| Gmail | `com.google.android.gm` | Cliente de correo Google |
| Google Maps | `com.google.android.apps.maps` | Mapas Google |
| Google Drive | `com.google.android.apps.docs` | Almacenamiento Drive |
| Google One | `com.google.android.apps.subscriptions.red` | Suscripciones y copias Google One |
| Google Meet | `com.google.android.apps.tachyon` | Videollamadas Google |
| Google TV | `com.google.android.videos` | Alquiler/streaming Google TV |
| Android Auto | `com.google.android.projection.gearhead` | Proyección en pantallas de automóvil |

#### Específicos de HyperOS 4 EEA / Android 17 (`9` — *omitibles con `-SkipExtraHos4`*)
| Nombre de la app / servicio | Nombre de paquete | Qué hace |
|---|---|---|
| Federated Compute | `com.google.android.federatedcompute` | Entrenamiento ML federado de Google en segundo plano |
| On-Device Personalization | `com.google.android.ondevicepersonalization.services` | Servicios Privacy Sandbox / personalización local de Android 17 |
| Android AICore | `com.google.android.aicore` | Stub OEM de Gemini Nano local *(evita descargas de modelos locales de varios GB; Gemini nube `com.google.android.apps.bard` sigue funcionando)* |
| Search Selector (EEA DMA) | `com.google.android.apps.setupwizard.searchselector` | Selector europeo de buscador/navegador solo usado en el asistente inicial |
| YGPS MediaTek | `com.mediatek.ygps` | Herramienta de pruebas de satélites GPS de ingeniería MediaTek |
| CameraTools Beta | `com.xiaomi.cameratools` | Volcador de logs de depuración de cámara (`DumpLogProvider`; **no** afecta la Cámara nativa) |
| Google Calendar | `com.google.android.calendar` | App duplicada *(se conserva **Calendario Xiaomi** `com.xiaomi.calendar` y el proveedor base del sistema)* |
| Android System Intelligence | `com.google.android.as` | Subtítulos instantáneos (*Live Caption*), respuestas inteligentes en notificaciones y predicción de apps *(consumía ~215 MB RAM residente; no afecta Gboard, Autocompletar ni `com.google.android.tts`)* |
| Private Compute Services | `com.google.android.as.oss` | Puente de red/modelos en segundo plano para `com.google.android.as` |

#### Reemplazo opcional de Google Teléfono / Mensajes / Contactos (ROM Global nativa o módulo KSU en EEA)
*(**NO forma parte de la limpieza automática.** Según tu región de ROM HyperOS 4, usa la vía que corresponde:)*
* **HyperOS 4 Global (`MI`, ej. `OS4.0.2.0.XOJMIXM`) — *SOLO Global, NO EEA*:** los 3 APKs nativos de Xiaomi (`MIUIContactsTGlobal`, `InCallUI` y `MiuiMmsGlobal`) ya vienen incluidos en `/product/priv-app/` junto con sus `privapp-permissions` en `/product/etc/permissions/privapp-permissions-miext.xml`. Usa la **opción `T`** de **[HyperOS4_Menu.bat](HyperOS4_Menu.bat)** *(o `.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -OnlySwitchXiaomiTelephonyGlobal`)* para restaurarlos, fijar `DIALER`/`SMS` y retirar las `4` apps de Google **sin instalar ningún módulo KSU**. *(El script verifica automáticamente que la ROM **no** sea EEA y que los 3 APKs existan antes de desinstalar Google.)*
* **HyperOS 4 EEA (`EU`, ej. `OS4.0.1.0.XOJEUXM`):** en EEA Xiaomi no incluye `MIUIContactsTGlobal` ni `InCallUI` en `/product/priv-app/`, así que debes instalar el módulo KSU `Xiaomi_Dialer_InCallUI_Messages_HOS4_EEA_v1.2-HOS4.zip` *(paso `7` / sección `2`: tras verificar al reiniciar que las 3 apps de Xiaomi cargaron bien, el propio módulo elimina automáticamente los `4` paquetes de Google/overlay, asigna `DIALER`/`SMS` y los restaura automáticamente si lo desinstalas).*

| Acción | Nombre de la app | Nombre de paquete | Rol / Función |
|---|---|---|---|
| **Retirado** | Teléfono de Google | `com.google.android.dialer` | Sustituido por marcador nativo Xiaomi |
| **Retirado** | Mensajes de Google | `com.google.android.apps.messaging` | Sustituido por Mensajes nativo Xiaomi |
| **Retirado** | Contactos de Google | `com.google.android.contacts` | Sustituido por Contactos nativo Xiaomi |
| **Retirado** | Overlay Teléfono Google MIUI | `com.android.phone.cust.overlay.miui` | Overlay que forzaba dialer de Google |
| **Activo (módulo KSU)** | Teléfono y Contactos Xiaomi | `com.android.contacts` | Rol **`DIALER`** predeterminado (`18.30.00.75`) |
| **Activo (módulo KSU)** | Interfaz de llamadas Xiaomi | `com.android.incallui` | Pantalla de llamada + grabadora (`40.01.64`, `targetSdk 37`) |
| **Activo (módulo KSU)** | Mensajes Xiaomi Global | `com.android.mms` | Rol **`SMS`** predeterminado (`18.0.0.54-gl`) |
| **Activo (ROM)** | Grabadora de llamadas MTK | `com.mediatek.callrecorder` | Servicio `CallRecorderService` presente |

#### Servicios MediaTek de voz deshabilitados (`pm disable-user --user 0`, `2`)
| Nombre del servicio | Nombre de paquete | Qué hace y por qué se deshabilita |
|---|---|---|
| MTK Voice Command | `com.mediatek.voicecommand` | Escucha de comandos de voz por hardware MediaTek *(deshabilitado a nivel de usuario sin eliminar el paquete `UID 1000`)* |
| MTK Voice Unlock | `com.mediatek.voiceunlock` | Desbloqueo por voz MediaTek (no usado) |

---

### 1.4. Paquetes esenciales conservados (Lista Roja HyperOS 4 EEA)

| Nombre | Paquete | Por qué se conserva |
|---|---|---|
| POCO Launcher / HyperOS Launcher *(mod)* | `com.mi.android.globallauncher` / `com.miui.home` | Escritorio, gestos y Recientes (`HOME` activo) |
| Plugin de SystemUI / FreeStyle Control Centre *(mod)* | `miui.systemui.plugin` | Centro de control y ajustes rápidos |
| Interfaz del sistema | `com.android.systemui` | Barra de estado, notificaciones y pantalla de bloqueo |
| Seguridad Xiaomi / Modded Security Center *(mod)* | `com.miui.securitycenter` | Permisos, batería, Game Turbo y seguridad base |
| Complemento y Núcleo de Seguridad | `com.miui.securityadd`, `com.miui.securitycore` | Motor de Game Turbo, ventanas flotantes y servicios de seguridad |
| PowerKeeper y PowerInsight *(HOS4)* | `com.miui.powerkeeper`, `com.miui.powerinsight` | Perfiles térmicos, tasa de refresco, energía y estadísticas de batería |
| Joyose y GPU Game Driver *(MT6899)* | `com.xiaomi.joyose`, `com.mediatek.mt6989.gamedriver` | Perfiles térmicos/juegos y driver gráfico del Dimensity 8400-Ultra |
| TouchService y NovaJarvis | `com.xiaomi.touchservice`, `com.novatek.novavis` | Calibración táctil y procesamiento de pantalla |
| HyperComm, VsimCore y ModemTestBox | `com.xiaomi.hypercomm`, `com.miui.vsimcore`, `com.xiaomi.mtb` | Comunicaciones HyperOS, soporte módem/radio y paquete `UID 1000` dormido *(si no usas Virtual SIM/roaming Xiaomi, `vsimcore` puede deshabilitarse opcionalmente en Grupo 2C)* |
| MIUI Global Layout | `com.mi.globallayout` | Adaptación de diseño global de interfaz |
| Buscar dispositivo | `com.xiaomi.finddevice` | Evita bootloop en HyperOS *(nunca desinstalar)* |
| Xiaomi Push (XMSF) | `com.xiaomi.xmsf` | Framework de notificaciones push del sistema *(opcionalmente deshabilitable junto a `xmsfkeeper` en Grupo 2B si no usas apps Xiaomi con Mi Push; Google FCM sigue intacto)* |
| Galería, Plugin HOS4 y Editor | `com.miui.gallery`, `com.hyper.gallery.plugin`, `com.miui.mediaeditor` | Visor, plugin de HyperOS 4 y editor nativo de fotos/videos |
| Cámara y CameraMind *(HOS4)* | `com.android.camera`, `com.xiaomi.cameramind` | Cámara nativa Xiaomi y motor IA de cámara *(quitar `cameramind` crashea Cámara)* |
| Administrador de archivos, Calendario y Sync | `com.mi.android.globalFileexplorer`, `com.xiaomi.calendar`, `com.google.android.syncadapters.calendar` | Explorador de archivos, calendario nativo Xiaomi y sincronización de Google Calendar *(en Global `XOJMIXM`)* |
| Telefonía activa y capa HyperPhone | `com.android.contacts`, `com.android.incallui`, `com.android.mms`, `com.mediatek.callrecorder`, `com.xiaomi.phone`, `com.xiaomi.incallui` | Suite nativa Xiaomi *(restaurada nativamente de `/product/priv-app/` vía **opción `T`** en Global `XOJMIXM`, o vía módulo KSU en EEA)* |
| Android Developer Verifier *(Android 17)* | `com.google.android.verifier` | Servicio de verificación de APKs en Android 17 *(quitarlo con `pm uninstall` puede romper instalaciones externas; neutralízalo de forma segura junto a `SafetyCore`, `Key Verifier` y **Play Auto Installs** con el módulo `#14` `HyperOS 4 Sorry Google Placeholders v1.1 + Anti-PAI`)* |
| Gboard y Gemini | `com.google.android.inputmethod.latin`, `com.google.android.apps.bard` | Teclado predeterminado y asistente en la nube |
| WebView, GMS, Play Store | `com.google.android.webview`, `com.google.android.gms`, `com.android.vending` | Motor web (`150.0.7871.181`), Play Services y tienda oficial |
| KernelSU Next | `com.rifsxd.ksunext` | Gestor root a nivel kernel |

---

## 2. Stack de módulos KernelSU Next en HyperOS 4 (enfoque limpio y catálogo de 16 módulos)

> [!TIP]
> **Stack limpio AOSP recomendado (configuración actual verificada en vivo en Global `OS4.0.2.0.XOJMIXM` — `7` módulos, *sin* `DisableApkVerification`):**
> `Hybrid Mount 6.2.6` + `Zygisk Next 1.5.3` + `SUSFS v2.4.0-R28` + `HMA-OSS oss-179` + **`Sorry Google Placeholders v1.1 + Anti-PAI`** + **`OptiHyperOS AOSP Efficiency v2.3`** + **`Official Launcher for POCO v1.1`** (`8.01.03.1383`).

> [!NOTE]
> La instalación de **todos estos módulos es completamente opcional**. Esta tabla refleja el **catálogo completo verificado en vivo** sobre HyperOS 4 / Android 17 (SDK 37); **no instales simultáneamente `#6` (`HyperOS 4 Launcher Mod`) y `#15` (`HyperOS 4 Official Launcher for POCO`)**, ya que ambos reemplazan el launcher del sistema. Los **8 módulos propios** (`#10` a `#16`, más la edición `[POCO Fix]` de `#6`) están centralizados con sus changelogs en **[POCO-X7-Pro-HyperOS4-KSU-Modules](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules)**.

| # | Módulo (`id`) | Versión | Estado verificado / Qué hace | Dónde obtenerlo |
|---:|---|---|---|---|
| 1 | **Hybrid Mount** (`hybrid_mount`) | `6.2.6` | Metamódulo de montaje (`OverlayFS` / `Magic Mount` / `VFS`) necesario en KernelSU Next v3+ (`degraded = false`, `0` errores, whiteouts `.remove` nativos) | [GitHub — Hybrid-Mount/meta-hybrid_mount](https://github.com/Hybrid-Mount/meta-hybrid_mount) |
| 2 | **Zygisk Next** (`zygisksu`) | `1.5.3 (880)` | Inyección Zygisk standalone para KernelSU (`[✅zygote, KernelSU 33365]`, `0` errores en Android 17) | [GitHub — Dr-TSNG/ZygiskNext](https://github.com/Dr-TSNG/ZygiskNext) |
| 3 | **SUSFS-FOR-KERNELSU** (`susfs4ksu`) | `v2.4.0-R28` | Oculta rastros de root, montajes y kernel personalizado (`status: ✅ SuS`, `verifiedboot = green`, `flash_locked = 1`) | [GitHub — sidex15/susfs4ksu-module](https://github.com/sidex15/susfs4ksu-module) |
| 4 | **HMA-OSS Zygisk** (`hma_oss_zygisk`) | `oss-179` | Backend Zygisk de *Hide My Applist OSS* (`[✅ System service loaded]`, junto con la app `org.frknkrc44.hma_oss`); oculta apps instaladas (root/mods) a otras apps | [GitHub — frknkrc44/HMA-OSS](https://github.com/frknkrc44/HMA-OSS/) |
| 5 | **DisableApkVerification** (`DisableApkVerification`) | `v4` | Desactiva la verificación estricta de firmas APK para permitir mods de terceros (`#6`–`#9`). *No necesario en el stack limpio oficial.* | [GitLab — mods-center/Apk-Signature-Verification-Patch](https://gitlab.com/mods-center/Apk-Signature-Verification-Patch) |
| 6 | **HyperOS 4 Launcher Mod (Rust/Flutter)** (`hyperos_rust_launcher_mod`) | `v1.4` / `v1.4-poco` | Reemplaza POCO Launcher por HyperOS 4 Launcher modificado (`com.miui.home` `8.01.02.9258`) + `HyperLauncherExt` (`3.9`). **Recomendado para POCO:** usa la edición **[`v1.4-poco`](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases/tag/rustlauncher-v1.4-poco)** (fix POCO integrado). *Alternativa oficial sin mods: `#15`.* | [GitLab original — Mods Center](https://gitlab.com/mods-center/HyperOS-Rust-Launcher-Mod) · [Release `rustlauncher-v1.4-poco`](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases/tag/rustlauncher-v1.4-poco) · [Telegram](https://t.me/kashis_cringey_stuffs) |
| 7 | **Modded Security Center** (`security_app_mod`) | `v8` | Centro de seguridad y Game Turbo modificados (`com.miui.securitycenter` `13.8.0-261020.0.1`, *opcional*) | [GitLab — mods-center/HyperOS-Security-Center](https://gitlab.com/mods-center/HyperOS-Security-Center) |
| 8 | **NewUI Package Installer V3** (`newui_package_installer`) | `3.0` | Instalador de paquetes con nueva interfaz (`com.google.android.packageinstaller` `17-15544436`, *opcional*) | [GitLab — mods-center/Package-Installer](https://gitlab.com/mods-center/Package-Installer) |
| 9 | **FreeStyle Control Centre Mod** (`freestyle_plugin_mod`) | `v1` | Centro de control personalizable (`miui.systemui.plugin` `18.3.2.34.0`, *opcional*) | [GitLab — mods-center/FreeStyle-Control-Center](https://gitlab.com/mods-center/FreeStyle-Control-Center) |
| 10 | **Xiaomi Dialer, InCallUI & Messages** (`xiaomi_dialer_mms_hos4_eea`) | `v1.2-HOS4` | Instala Teléfono/Contactos, InCallUI (+ grabadora) y Mensajes nativos de Xiaomi en EEA (`/system_ext/priv-app/`, `65` `privapp-permissions`). *En Global `XOJMIXM` no se necesita: usa **opción `T`**.* | [Releases — `dialer-v1.2-HOS4`](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases/tag/dialer-v1.2-HOS4) · [Archivos](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/tree/main/Xiaomi_Dialer_InCallUI_Messages_HOS4_EEA) |
| 11 | **HyperOS 4 Flagship Visual Unlock (`rodin`)** (`hos4_flagship_visual_rodin`) | `v2.0.1` | **WebUI nativa en KernelSU Next** (`8` interruptores, 3 perfiles rápidos): `Texturas Avanzadas`, `Vidrio Líquido`, `Visual Gen 5/6`, `Computility V1/V2`, **Recientes Apilados** en POCO Launcher stock *(no requiere `Hybrid Mount` ni `DisableApkVerification`)* | [Releases — `visual-v2.0.1`](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases/tag/visual-v2.0.1) · [Archivos](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/tree/main/HyperOS4_Flagship_Visual_Unlock_rodin) |
| 12 | **HyperOS 4 90Hz Refresh Rate Unlock (`rodin`)** (`hos4_90hz_unlock_rodin`) | `v1.0` | Parchea dinámicamente `rodin.xml` para añadir **`90 Hz`** junto a `60` y `120 Hz` en *Ajustes → Pantalla* *(requiere `Hybrid Mount`, **no** requiere `DisableApkVerification`)* | [Releases — `refresh90hz-v1.0`](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases/tag/refresh90hz-v1.0) · [Archivos](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/tree/main/HyperOS4_90Hz_Unlock_rodin) |
| 13 | **HyperOS 4 5 Notification Icons (`rodin`)** (`hos4_5_notif_icons_rodin`) | `v1.0` | Overlay RRO estático en `/product/overlay/` que habilita **`1 / 3 / 5 iconos`** de notificación en la barra de estado *(requiere `Hybrid Mount`, **no** requiere `DisableApkVerification`)* | [Releases — `notif5icons-v1.0`](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases/tag/notif5icons-v1.0) · [Archivos](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/tree/main/HyperOS4_5_Notif_Icons_rodin) |
| 14 | **HyperOS 4 Sorry Google Placeholders (`v6.7`) + Anti-PAI** (`hos4_sorry_google_placeholders`) | `v1.1` | Reemplaza `com.google.android.verifier`, `safetycore` y `contactkeys` por placeholders vacíos (`v6.7`, `vc=99999`, `0` permisos) y desde **`v1.1`** oculta por **whiteout no destructivo** `PlayAutoInstallStubApp` (`PAI`) y `AndroidDeveloperVerifier/oat` (`whiteouts=2, opaque=0`, *cero* reinstalaciones; **no** requiere `DisableApkVerification`) | [Releases — `sorrygoogle-v1.1`](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases/tag/sorrygoogle-v1.1) · [Archivos](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/tree/main/HyperOS4_SorryGoogle_Placeholders_rodin) |
| 15 | **HyperOS 4 Official Launcher for POCO (`rodin`)** (`hos4_official_launcher_rodin`) | `v1.1` | Reemplaza POCO Launcher por **HyperOS 4 Launcher oficial firmado por Xiaomi sin modificar** (`com.miui.home` **`RELEASE-8.01.03.1383-261207-12101349-R`**, `hyperos.rustruntime.v5`), whiteout no destructivo de `MiLauncherGlobal` y `42` `privapp-permissions` (**no** requiere `DisableApkVerification`; **no instalar junto a `#6`**) | [Releases — `launcher-v1.1`](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases/tag/launcher-v1.1) · [Archivos](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/tree/main/HyperOS4_Official_Launcher_rodin) |
| 16 | **HyperOS 4 OptiHyperOS AOSP Efficiency (`rodin`)** (`opti_hyperos_rodin`) | `v2.3` | **Eficiencia estilo AOSP con WebUI nativa** (`0` montajes, SUSFS-safe y EVONIX-safe, **cero solape** con `Debloat-Optimize v1.5`): tuning persistente de VM/ZRAM (`page-cluster=0`, `swappiness`, `vfs=60`, `stat_interval=10`), LMKD/ART `system.prop`, UFS `iostats=0` (preserva `adios`/`cpq`), `uclamp` de `background`/`system-background` (respeta PowerHAL en `top-app`), Doze y Phantom Procs/Freezer | [Releases — `optihyperos-v2.3`](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases/tag/optihyperos-v2.3) · [Archivos](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/tree/main/HyperOS4_OptiHyperOS_AOSP_rodin) |

*(Requisitos puntuales: **SUSFS-FOR-KERNELSU** requiere un kernel compilado con soporte SUSFS como EVONIX; **HMA-OSS Zygisk** requiere **Zygisk Next** — módulo `#2` — y su app acompañante `org.frknkrc44.hma_oss`; los mods de interfaz `#6` a `#9` requieren **DisableApkVerification** — módulo `#5` — instalado y reiniciado previamente; los módulos propios `#10`, `#12`, `#13` y `#15` requieren **Hybrid Mount** — módulo `#1` — sin necesitar `DisableApkVerification`, `#14` usa `Hybrid Mount` con whiteout real y respaldo `mount --bind`, y **`#11` y `#16` no requieren ninguno**.)*

> [!WARNING]
> **Compatibilidad de mods de interfaz con Android 17 (SDK 37):** usa únicamente versiones actualizadas compatibles con **HyperOS 4 / Android 17** (como las versiones listadas arriba). Instalar mods antiguos compilados para HyperOS 3 puede provocar cierres de `SystemUI` o bootloop.

### 2.1. Guía rápida para instalar módulos y mods en KernelSU Next (opcional)

> [!NOTE]
> Este procedimiento aplica **únicamente para KernelSU / KernelSU Next** *(en otros gestores de root el procedimiento podría ser diferente)*.

1. **Desactivar «Desmontar módulos por defecto» (*Unmount modules by default*) *(obligatorio para montar módulos de sistema)*:**
   * Abre **KernelSU Next → pestaña Ajustes** y desactiva la opción **Desmontar módulos por defecto**.
2. **Instalar el metamódulo Hybrid Mount *(obligatorio en KernelSU Next v3+ para módulos con carpeta `system/`)*:**
   * Descarga e instala **[Hybrid Mount (`6.2.6`, Releases)](https://github.com/Hybrid-Mount/meta-hybrid_mount/releases)**, elige **OverlayFS** o **Magic Mount** *(**OverlayFS** suele tener menos errores, aunque ambos funcionan)* y **reinicia**.
3. **Instalar módulos base y *(opcional)* el módulo de telefonía nativa Xiaomi:**
   * Instala **[Zygisk Next (`1.5.3`)](https://github.com/Dr-TSNG/ZygiskNext/releases)**, **[SUSFS-FOR-KERNELSU (`v2.4.0-R28`)](https://github.com/sidex15/susfs4ksu-module/releases)** y **[HMA-OSS](https://github.com/frknkrc44/HMA-OSS/releases)** *(si los usas)*, reiniciando y verificando que arranquen sin errores.
   * *(Opcional — solo si deseas tener las apps de telefonía nativas de Xiaomi en EEA)* Descarga e instala **[Xiaomi_Dialer_InCallUI_Messages_HOS4_EEA_v1.2-HOS4.zip (Release `dialer-v1.2-HOS4`)](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases/tag/dialer-v1.2-HOS4)** y **reinicia** *(requiere los pasos `1` y `2`, pero **no** requiere `DisableApkVerification`)*. Este módulo instala **Teléfono/Contactos**, **InCallUI (con grabadora de llamadas)** y **Mensajes** de Xiaomi en `/system_ext/priv-app/` con sus `65` permisos `privapp` para Android 17; al reiniciar, tras confirmar que las 3 apps Xiaomi cargaron bien, **elimina automáticamente las apps de telefonía de Google** (`com.google.android.dialer`, `com.google.android.apps.messaging`, `com.google.android.contacts` y `com.android.phone.cust.overlay.miui`) y asigna los roles **`DIALER = com.android.contacts`** y **`SMS = com.android.mms`** *(y si desinstalas el módulo desde KernelSU Next, las restaura automáticamente al reiniciar)*.
   * *(Opcional — solo si deseas activar Texturas Avanzadas + Vidrio Líquido, Recientes Apilados en POCO Launcher stock y animaciones flagship en el POCO X7 Pro)* Descarga e instala **[HyperOS4_Flagship_Visual_Unlock_rodin_v2.0.1.zip (Release `visual-v2.0.1`)](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases/tag/visual-v2.0.1)** y **reinicia** *(no requiere `Hybrid Mount` ni `DisableApkVerification`; trae **WebUI nativa en KernelSU Next → Módulos → WebUI** bilingüe ES/EN con 5 funciones activadas por defecto + 3 opcionales en stock como `COMPUTILITY_V2_CPU`, `FREEFORM_SHADOW` y `FREEFORM_CORNER`, detallando qué activa/desactiva cada interruptor y con 3 perfiles rápidos)*. Tras reiniciar, ve a *Ajustes → Pantalla y brillo → Texturas avanzadas* para alternar entre **Transparente (Vidrio Líquido)** y **Clásico**, y a *Ajustes → Pantalla de inicio → Organizar elementos en Recientes* para seleccionar **Apilado**.
   * *(Opcional — solo si deseas desbloquear la opción nativa `90 Hz` junto a `60` y `120 Hz` en Ajustes)* Descarga e instala **[HyperOS4_90Hz_Unlock_rodin_v1.0.zip (Release `refresh90hz-v1.0`)](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases/tag/refresh90hz-v1.0)** y **reinicia** *(requiere los pasos `1` y `2`, pero **no** requiere `DisableApkVerification`; parchea dinámicamente `rodin.xml` al instalar)*. Tras reiniciar, aparecerán **60 / 90 / 120 Hz** en *Ajustes → Pantalla y brillo → Frecuencia de actualización → Personalizada*.
   * *(Opcional — solo si deseas mostrar hasta `5` iconos de notificación en la barra de estado)* Descarga e instala **[HyperOS4_5_Notif_Icons_rodin_v1.0.zip (Release `notif5icons-v1.0`)](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases/tag/notif5icons-v1.0)** y **reinicia** *(requiere los pasos `1` y `2`, pero **no** requiere `DisableApkVerification`; overlay RRO estático ligero sin tocar `Settings.apk` ni `SystemUI`)*. Tras reiniciar, aparecerán **1 / 3 / 5 iconos** en *Ajustes → Notificaciones y barra de estado → Personalizar visualización de los iconos*.
   * *(Opcional — solo si deseas neutralizar y bloquear con placeholders vacíos `Android Developer Verifier`, `SafetyCore`, `Key Verifier` y ocultar permanentemente **Play Auto Installs** vía whiteout)* Descarga e instala **[HyperOS4_SorryGoogle_Placeholders_rodin_v1.1.zip (Release `sorrygoogle-v1.1`)](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases/tag/sorrygoogle-v1.1)** y **reinicia** *(usa `Hybrid Mount` con whiteouts reales `.remove` o respaldo `mount --bind`, **no** requiere `DisableApkVerification` y revierte todo limpiamente al desinstalar)*.
   * *(Opcional — recomendado para el enfoque limpio: eficiencia estilo AOSP en RAM/ZRAM/LMKD/UFS/`uclamp`/Doze con WebUI nativa)* Descarga e instala **[HyperOS4_OptiHyperOS_AOSP_rodin_v2.3.zip (Release `optihyperos-v2.3`)](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases/tag/optihyperos-v2.3)** y **reinicia** *(no requiere `Hybrid Mount` ni `DisableApkVerification`, añade **0 montajes** en `/proc/mounts` y **no se solapa** con `Debloat-Optimize v1.5`)*.
   * *(Opcional — solo si deseas reemplazar POCO Launcher por el **HyperOS 4 Launcher oficial sin modificar** `RELEASE-8.01.03.1383` en lugar de usar un mod de terceros)* Descarga e instala **[HyperOS4_Official_Launcher_rodin_v1.1.zip (Release `launcher-v1.1`)](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases/tag/launcher-v1.1)** y **reinicia** *(requiere los pasos `1` y `2`, **no** requiere `DisableApkVerification`, no debe combinarse con `HyperOS 4 Launcher Mod` y restaura POCO Launcher al desinstalar)*.
4. ***(Solo si vas a usar mods de interfaz de sistema compatibles con Android 17 — requiere obligatoriamente los pasos `1` y `2` anteriores: «Desmontar módulos por defecto» desactivado + Hybrid Mount instalado y reiniciado)*** **Instalar `DisableApkVerification` y tus mods de interfaz:**
   * Sin ambos requisitos previos (pasos `1` y `2`), los archivos de sistema de `DisableApkVerification` y de los mods de interfaz no se montarán.
   * Descarga e instala primero la última versión compatible con HyperOS 4 de **[DisableApkVerification (`v4`)](https://gitlab.com/mods-center/Apk-Signature-Verification-Patch)** y **reinicia**.
   * Después instala los mods de interfaz que desees de la tabla anterior (**[HyperOS 4 Launcher Mod](https://gitlab.com/mods-center/HyperOS-Rust-Launcher-Mod)**, **[Modded Security Center](https://gitlab.com/mods-center/HyperOS-Security-Center)**, **[NewUI Package Installer V3](https://gitlab.com/mods-center/Package-Installer)**, **[FreeStyle Control Centre Mod](https://gitlab.com/mods-center/FreeStyle-Control-Center)**), reiniciando tras instalar.
5. ***(Solo si instalas HyperOS 4 Rust Launcher Mod `hyperos_rust_launcher_mod` en POCO)*** **Aplicar el fix de compatibilidad POCO (2 maneras disponibles) y recomendación de widgets:**
   * En equipos `POCO`, `PackageManagerServiceImpl.initIgnoreApps()` omite `/product/priv-app/MiuiHome` siempre que exista `/product/priv-app/MiLauncherGlobal` (y ambos launchers comparten `14` `ContentProvider`, por lo que no pueden coexistir). Para que funcione en POCO tienes **dos maneras** de hacerlo:
     * **Manera 1 — Instalar el módulo oficial de Kashi y aplicar el fix con el script:** instala el módulo oficial desde **[GitLab (`mods-center/HyperOS-Rust-Launcher-Mod`)](https://gitlab.com/mods-center/HyperOS-Rust-Launcher-Mod)** en KernelSU Next y, **antes de reiniciar**, abre **[HyperOS4_Menu.bat](HyperOS4_Menu.bat)** y ejecuta la **opción `4`** *(o `.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -OnlyFixRustLauncherPoco`)*; después **reinicia**. Esto aplica de forma no destructiva dentro del módulo: `system.prop` (`ro.miui.product.home=com.miui.home`), el whiteout `MiLauncherGlobal/.remove` para Hybrid-Mount *(o `mknod c 0 0` en OverlayFS estándar)*, agrega `com.mi.appfinder.normal.permission.FINDER_ACCESS` a `privapp-permissions-com.miui.home-mod.xml` para Android 17 (`enforce`) y limpia la caché de escaneo *(si actualizas a una versión futura desde GitLab, vuelve a ejecutar la opción `4` antes de reiniciar)*.
     * **Manera 2 — Instalar directamente nuestra versión modificada con el fix integrado (sin script):** descarga e instala **[HyperOS4_RustLauncherMod_v1.4_POCO_Fix.zip (Release `rustlauncher-v1.4-poco`)](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases/tag/rustlauncher-v1.4-poco)** *(conserva intactos los binarios originales de **🅺🅰🆂🅷🅸 / Mods Center** en [GitLab](https://gitlab.com/mods-center/HyperOS-Rust-Launcher-Mod))*, el cual aplica todo el fix POCO automáticamente al flashear y solo requiere **reiniciar**.
   * En cualquiera de las dos maneras, para volver a POCO Launcher basta con desactivar o eliminar el módulo en KernelSU Next y reiniciar.
   * **Recomendación si quieres Super Widgets / widgets de HyperOS:** instálalo junto con **[HyperOS App Vault (`mods-center/HyperOS-App-Vault`)](https://gitlab.com/mods-center/HyperOS-App-Vault)**, abre **HyperLauncherExt → Selector de widgets (App Vault) → `App Vault MIUI`** y reinicia el launcher.
   * **Otras alternativas de launcher:** **[HyperOS 4 Official Launcher for POCO (`launcher-v1.1`)](https://github.com/como-cuando-que/POCO-X7-Pro-HyperOS4-KSU-Modules/releases/tag/launcher-v1.1)** *(oficial sin modificar `8.01.03.1383`, no requiere `DisableApkVerification`)* o el mod tradicional **[GitLab — mods-center/HyperOS-Launcher](https://gitlab.com/mods-center/HyperOS-Launcher)** *(nunca instales dos módulos de launcher a la vez)*.

> [!IMPORTANT]
> **Reinicia siempre tras instalar módulos** y no mezcles módulos de interfaz sin confirmar compatibilidad con Android 17.

---

## 3. Ajustes activos y compilación ART `speed` (con explicación)

### 3.1. Ajustes persistentes aplicados (sin tocar kernel ni multitarea)

| Comando / Configuración | Valor activo | Qué hace |
|---|---|---|
| `setprop persist.traced.enable 0` + `stop traced` + `stop traced_probes` | `0` (`stopped`) | Desactiva el daemon de trazado de rendimiento **Perfetto** (`traced` y `traced_probes`), que solo sirve para perfiles de desarrolladores y consume memoria/CPU en segundo plano de forma innecesaria. |
| `setprop persist.sys.misight.detectswtich 0` + `ue_mode off` + `stop misight` | `0` / `off` (`stopped`) | Detiene el daemon nativo de eventos/diagnóstico **MiSight** (`/system_ext/bin/misight`) y lo mantiene detenido en cada arranque desde `/data/adb/service.d/block_pai_hos4.sh` para evitar recolección de métricas locales continuas. |
| `settings put system power_center_5g_save_mode 0` | `0` | Desactiva el modo de ahorro agresivo de 5G de HyperOS para evitar que baje innecesariamente de 5G a 4G cuando hay cobertura. |
| Guardián de arranque (`/data/adb/service.d/block_pai_hos4.sh`) + `pai_selection_page_complete = 1` + `send_action_app_error = 0` | Activo | Retira cualquier actualización de **Play Auto Installs** (`android.autoinstalls.config.Xiaomi.model`) que Google Play Store intente reactivar en `/data/app/` al iniciar sesión y reaplica en cada arranque `stop misight` + `send_action_app_error = 0` *(porque `init.misight.rc` y Android los restablecen al reiniciar)*, sin añadir montajes en `/proc/mounts` (100 % compatible con SUSFS y reversible con el script `02`). |
| `cmd package compile -m speed -f <paquete>` | `speed` | Compila por adelantado (**AOT**) todo el código DEX de la app a código nativo `arm64`. Reduce la carga de CPU, evita compilación JIT al vuelo y mejora la fluidez de aperturas y animaciones. |

### 3.2. Cobertura verificada de compilación ART `speed` (post-módulos y apps)
* **Cuándo ejecutarla:** una vez instalados tus módulos/mods definitivos y todas tus apps personales, ejecuta la **opción `5`** en **[HyperOS4_Menu.bat](HyperOS4_Menu.bat)** *(o `.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -OnlyArtCompile -CompileUserApps`)*. No vuelve a desinstalar nada ni requiere reinicio y muestra progreso `[i/N]` en vivo.
* **Cobertura del bloque core (`28` candidatas, omitiendo automáticamente las no presentes):** incluye SystemUI, `miui.systemui.plugin`, Ajustes, Seguridad, Game Turbo (`securityadd`), Instalador de paquetes, Cámara, Galería/Plugin/Editor, Telefonía/InCallUI/Mensajes, Fondos, Archivos, Gboard, Calendario, Reloj, Calculadora, Grabador de pantalla y Grabadora de voz.
* **Resultado verificado en `OS4.0.2.0.XOJMIXM` (`18 / 18` apps core con DEX + `38 / 38` apps de usuario con DEX en `arm64: [status=speed]`, `0` fallos):** `miui.systemui.plugin` y `com.google.android.packageinstaller` pasan de `run-from-apk` a `speed`; las `2` apps core sin DEX compilable (`com.miui.home` Rust/Flutter y `com.miui.gallery`) y los `2` placeholders vacíos sin DEX (`com.google.android.contactkeys` y `com.google.android.safetycore`) se omiten limpiamente.

### 3.3. Privacidad, Memoria, USB ADB y Ocultación Root (Checklist Post-Módulos)

El debloat de paquetes + ajustes globales de la sección `1.1` cierra la gran mayoría de la telemetría de Xiaomi y Google. Para cerrar también SDKs embebidos (`miadsdk`, `AdMob`, `OneTrack`, `Firebase`), proteger la memoria flash y dejar lista la ocultación root en bancos/juegos, aplica estos pasos complementarios:

1. **Los 2 ajustes manuales en tu cuenta Google:** ve a *Ajustes → Google → Todos los servicios → **Uso y diagnóstico*** y apágalo; luego ve a *Ajustes → Google → Todos los servicios → **Anuncios*** y pulsa **Eliminar ID de publicidad** *(evita el perfilado publicitario cruzado entre apps)*.
2. **Activar DNS Privado (`DoT`) a nivel de sistema:** puedes hacerlo directamente desde **[HyperOS4_Menu.bat](HyperOS4_Menu.bat)** (**opción `E -> 6`** / `-OnlySetPrivateDns -PrivateDnsHost "dns.adguard-dns.com"`), o manualmente en *Ajustes → Más opciones de conectividad → DNS privado* con `dns.adguard-dns.com`, **uBlockDNS** o **NextDNS**. Bloquea dominios de anuncios y telemetría en todo el sistema con `0 %` consumo extra de batería.
3. **Limpieza opcional si usas `NewUI Package Installer V3` y apps stock de Xiaomi:**
   * Dentro de **Archivos**, **Seguridad** y **Temas**, desactiva las opciones de *Recibir recomendaciones / Anuncios personalizados* en sus ajustes internos.
   * Si instalaste `NewUI Package Installer V3` (`com.google.android.packageinstaller`), el instalador duplicado de Xiaomi (`com.miui.global.packageinstaller`) queda redundante con SDKs de OneTrack/Firebase activos; usa la **opción `P`** de **[HyperOS4_Menu.bat](HyperOS4_Menu.bat)** *(o `.\scripts\01_limpieza_y_optimizacion_hos4_eea_evonix.ps1 -OnlyRemoveMiuiInstaller`)* para retirarlo tras verificar automáticamente que el nuevo instalador responde por defecto.
4. **Verificar «Extensión de memoria» apagada (`persist.miui.extm.enable = 0`):** ve a *Ajustes → Ajustes adicionales → Extensión de memoria* y asegúrate de tenerla desactivada (`Desactivado`). Con `12 GB` de RAM física + `12 GB` de ZRAM `lz4` stock no hace falta usar swap en almacenamiento UFS, evitando desgaste innecesario del chip flash.
5. **Checklist de ocultación Root si usas apps bancarias o juegos con detección estricta:**
   * **`HMA-OSS` (`config.json` obligatorio):** tener el módulo Zygisk cargado **no oculta ninguna app por sí solo** hasta que abras **HMA-OSS**, crees una plantilla *Blacklist* incluyendo `KernelSU Next` (`com.rifsxd.ksunext`), `HMA-OSS` (`org.frknkrc44.hma_oss`) y herramientas root (por ejemplo `Swift Backup`), y la asignes en `Scope` a tus apps bancarias, pagos o juegos.
   * **`TrickyStore` (`target.txt` limpio):** deja únicamente `com.google.android.gms!`, `com.google.android.gsf!`, `com.android.vending!` y las apps reales que requieran atestación (evita dejar utilidades del sistema o placeholders vacíos dentro de `target.txt`).
   * **`SUSFS` (`spoof_uname`):** si alguna app bancaria rechaza el string personalizado del kernel (`EVONIX`) al consultar `uname -r`, activa el *spoof* de `uname` desde la WebUI de **SUSFS**.
   * *(Opcional)* **Activar «Instalar vía USB» y «Depuración USB (Ajustes de seguridad)» por root:** si Xiaomi bloquea `adb install` con `INSTALL_FAILED_USER_RESTRICTED` o pide Cuenta Mi/SIM, ejecuta la **opción `U`** del menú (`-OnlyEnableAdbUsbSecurity`).

---

## 4. Resultados de auditoría en vivo en el dispositivo de pruebas

### 4.1. Stack limpio estilo AOSP — HyperOS 4.0.2.0 Global (`OS4.0.2.0.XOJMIXM` + `v1.5` + `7` módulos)
* **Sistema y módulos (`7/7` activos, cero `DisableApkVerification`):** **`6.6.144-EVONIX-HOS-V4.6.1`**, KernelSU Next `v3.4.2`, **SELinux `Enforcing`**, `Hybrid Mount 6.2.6` (`whiteouts=3, opaque=0, degraded=false`), `Zygisk Next 1.5.3`, `SUSFS v2.4.0-R28`, `HMA-OSS oss-179`, **`Sorry Google Placeholders v1.1 + Anti-PAI`** (`PlayAutoInstallStubApp` y `AndroidDeveloperVerifier/oat` ocultos por whiteout; `3/3` placeholders `v6.7` exactos), **`OptiHyperOS AOSP Efficiency v2.3`** (`0` montajes, 1:1 verificado con kernel) y **`Official Launcher for POCO v1.1`** (`com.miui.home RELEASE-8.01.03.1383`, `78` permisos concedidos, `0` errores `privapp`).
* **Privacidad, anuncios y telemetría (`v1.5`):** `ad_aaid = null`, `activity_starts_logging_enabled = 0`, `personalized_ad_enabled = 0`, `upload_apk_enable = 0`, **`8/8` kill switches `AdServices` (`sync = persistent`)**, **`6/6` daemons detenidos** (`bt_dump`, `wifi_dump`, `emdlogger`, `charge_logger`, `mobile_log_d`, `vendor.mbrain-default`), **`6` apps opcionales de Grupo 2C deshabilitadas** incluido **`com.google.ar.core`** con `/data/adb/.hos4_disable_arcore` (Google App y Gemini intactos), **DNS Privado `dns.adguard-dns.com`**, telefonía nativa Xiaomi (`DIALER=com.android.contacts`, `SMS=com.android.mms`) y **`PAI` 100 % ausente**.
* **Memoria, estabilidad y salud:** **`7.57 GB` RAM disponibles (`MemAvailable`)** de `11.03 GB` útiles, **ZRAM ratio `3.72×`** (`442 MB` comprimidos en `119 MB` físicos bajo `OptiHyperOS v2.3`), `Wake Locks: size=0`, **`0` crashes**, **`0` tombstones**, **`0` ANRs** y **`0` errores `privapp`**.

### 4.2. Catálogo completo anterior — HyperOS 4 EEA (`OS4.0.1.0.XOJEUXM`, `15` módulos)
* **Sistema y seguridad:** **HyperOS 4 EEA (`OS4.0.1.0.XOJEUXM`)** · Android 17 (SDK 37 · parche `2026-11-01`) · **`6.6.144-EVONIX-HOS-V4.6.1`** · **SELinux `Enforcing`** · **`verifiedboot = green`** · **`flash_locked = 1`** *(con SUSFS `v2.4.0-R28` activo)* · **`15 / 15` módulos KernelSU Next verificados** (**Hybrid Mount `6.2.6`**: `OverlayFS`, `degraded = false`, `0` errores; **Zygisk Next `1.5.3`**, **SUSFS `v2.4.0-R28`**, **HMA-OSS `oss-177`** `[✅ System service loaded]`, **DisableApkVerification `v4`**, **HyperOS 4 Launcher Mod `v1.4`** o **HyperOS 4 Official Launcher for POCO `v1.0`** `[com.miui.home RELEASE-8.01.03.330, 78 permisos concedidos, 0 errores privapp]`, **Modded Security Center `v8`**, **NewUI Package Installer `3.0`**, **FreeStyle Control Centre `v1`**, **Xiaomi Dialer/InCallUI/Messages `v1.2-HOS4`**, **HyperOS 4 Flagship Visual Unlock `v1.1`** `[isBionicsEnabled=true, computilityLevel=2025-5, GLASS_FAILS=0]`, **HyperOS 4 90Hz Refresh Rate Unlock `v1.0`** `[modeId=4, 90.0 Hz]`, **HyperOS 4 5 Notification Icons `v1.0`** `[STATE_ENABLED, mPriority=61, iconLimit=5]`, **HyperOS 4 Sorry Google Placeholders `v1.0`** `[3/3 paquetes en v6.7 / vc=99999, SHA-256 exacto, 0 procesos activos]`).
* **Estabilidad profunda:** **`0` crashes** (`FATAL = 0`, `native = 0`) · **`0` errores `privapp`** (permisos privilegiados de Launcher, Dialer/InCallUI/Messages, Security Center y Package Installer concedidos con `granted=true`) · **`0` tombstones** · **`0` ANRs** · **`0` OOM / kernel panics** · **`0` wakelocks activos** (`Wake Locks: size=0`).
* **CPU, RAM, ZRAM, I/O y pantalla:**
  * **RAM (`11.03 GB` útiles):** **`7.64 GB` disponibles (`MemAvailable`)** (`2.45 GB` libres + `4.72 GB` caché).
  * **ZRAM (`12 GB [lz4]`, `extm = 0`, `swappiness = 100`, `page-cluster = 3` — 100 % stock):** **`888 MB` usados** comprimidos en **`271 MB` físicos** (ratio **`3.27×`**) · **`11.13 GB` libres**.
  * **Kernel EVONIX 4.6.1 intacto:** UFS **`sdc [cpq] / sda-sdb [adios]`** · TCP **`bbr`** · CPU **`schedutil`** (3 clústeres).
  * **Pantalla:** `1220×2712` **activa a `120.00 Hz`** (`30 / 60 / 90 / 120 Hz`).
* **Integridad de limpieza, mods de interfaz y telefonía nativa Xiaomi:**
  * **`130 / 130` paquetes retirados (`0` resucitados)** *(`126` por limpieza incluido GetApps `com.xiaomi.mipicks` retirado opcionalmente tras actualizar `XMSF` a `6.2.67-G` + `4` de telefonía Google/overlay sustituidos por el módulo Xiaomi)* · **`2 / 2` servicios MTK de voz deshabilitados**.
  * `privacy_status_msa = 0`, `miui_updater_enable = 0`, `ota_disable_automatic_update = 1`, `traced = stopped`, `traced_probes = stopped`, `power_center_5g_save_mode = 0`, `preferred_network_mode = 33,33`.
  * **Launcher y mods activos:** **`HOME = com.miui.home`** (`RELEASE-8.01.02.9258-261013-11132207-R`, `ro.miui.product.home = com.miui.home`, `/product/priv-app/MiLauncherGlobal` oculto por whiteout, `HyperLauncherExt 3.9` activo) · **`Security Center`** (`13.8.0-261020.0.1`) · **`SystemUI Plugin`** (`18.3.2.34.0`) · **`Package Installer`** (`17-15544436`, `targetSdk 37`).
  * **Telefonía y componentes base:** **`DIALER = com.android.contacts`** (`18.30.00.75`), **`InCallUI`** (`40.01.64`), **`SMS = com.android.mms`** (`18.0.0.54-gl`), **`CallRecorderService`** (`com.mediatek.callrecorder`), `IME = Gboard`, `WebView = 150.0.7871.181`.
  * **ART `speed` completada (`0` fallos):** **`16 / 16`** apps core con DEX (`18 / 18` procesadas; `com.miui.home` Rust/Flutter y `com.miui.gallery` sin DEX) + **`38 / 38`** apps de usuario con DEX (`40 / 40` procesadas; `2` paquetes auxiliares sin DEX) verificadas en **`arm64: [status=speed]`**.
* **Verificación adicional en HyperOS 4.0.2.0 Global (`OS4.0.2.0.XOJMIXM`, `rodin_global`):**
  * **Compatibilidad confirmada:** `6.6.144-EVONIX-HOS-V4.6.1`, KernelSU Next `v3.4.2`, Hybrid Mount `6.2.6`, `SELinux Enforcing`, `hyperos.rustruntime.v5`, runtime/firma de launcher y todos los módulos propios de HyperOS 4 (`Visual Unlock v2.0.1` con WebUI configurable `5/8` activo, `90Hz Unlock v1.0`, `5 Notification Icons v1.0`, `Sorry Google Placeholders v1.0`, `Official Launcher v1.0` y `Rust Launcher Mod v1.4 POCO Fix`).
  * **Limpieza, telefonía nativa, privacidad y ART:** **`0` paquetes resucitados** de toda la limpieza base *(incluido `com.miui.virtualsim`, `GetApps` tras actualizar `XMSF 6.2.67-G` / `SecurityAdd 9.12.15` / `Gallery 5.4.3.12` / `MediaEditor 2.10.43`, y `com.miui.global.packageinstaller` retirado manteniendo `NewUI Package Installer V3`)*, **`2` servicios MTK de voz deshabilitados**, **`9/9` ajustes globales + `traced`/`misight` detenidos + `block_pai_hos4.sh` en `service.d`**, **telefonía nativa Xiaomi restaurada sin módulo KSU** (`DIALER=com.android.contacts`, `InCallUI 40.01.63`, `SMS=com.android.mms`, `CallRecorderService`), **`uBlockDNS` (`DoT`)**, **ID publicitario eliminado**, **`HMA-OSS` configurado (`config.json`)**, **`extm=0`**, **USB/ADB security (`1/1/1`)**, **`task_stack_view_layout_style=2` (Recientes Apilados)** y **ART `speed` verificado (`18/18` core con DEX + `38/38` apps de usuario con DEX de `40`, `0` fallos)**.
  * **Salud y estabilidad:** **`7.76–7.88 GB` RAM disponibles**, **`10.60–10.99 GB` ZRAM libre (`3.29–3.33×`)**, **`UFS sdc [cpq] / sda-sdb [adios]`**, **`120.00 Hz`**, **`0` crashes**, **`0` tombstones**, **`0` ANRs** y **`0` errores `privapp`**.

---

## 5. Cómo revertir cambios y restaurar cualquier app desinstalada

> [!TIP]
> Todas las acciones de restauración de apps (incluido un **selector numerado automático** para las apps de `/product/data-app/`), rehabilitación de servicios MediaTek, restablecimiento de ART y reversión de ajustes están integradas en las **opciones `7` y `8` de [HyperOS4_Menu.bat](HyperOS4_Menu.bat)** ([00_menu_hos4_eea_evonix.ps1](scripts/00_menu_hos4_eea_evonix.ps1)).

### 5.1. Restaurar cualquier app desinstalada

Según el tipo de paquete eliminado, usa el método correspondiente *(no necesitas flashear la ROM ni perder datos)*:

1. **Apps y servicios de sistema (sección `1.3`, eliminados con `pm uninstall --user 0`):**
   ```powershell
   adb shell cmd package install-existing <nombre.del.paquete>
   ```
   *Ejemplos:* `adb shell cmd package install-existing com.xiaomi.aicr` · `adb shell cmd package install-existing com.google.android.calendar`
   *(Si desinstalas el módulo `Xiaomi_Dialer_InCallUI_Messages_HOS4_EEA.zip` `v1.2-HOS4` desde KernelSU Next, al reiniciar restaurará automáticamente `com.google.android.dialer`, `com.google.android.apps.messaging`, `com.google.android.contacts` y `com.android.phone.cust.overlay.miui`; si solo lo desactivas temporalmente, puedes restaurarlos a mano con `cmd package install-existing`.)*

2. **Apps preinstaladas en `/product/data-app/` (sección `1.2`, como Brújula, Escáner, Notas, Clima, Mi Remote, ShareMe, Google News, etc.):**
   Sus APKs originales firmados siguen guardados dentro de `/product/data-app/` en la ROM:
   ```powershell
   # 1. Listar las carpetas de APKs originales disponibles en la ROM:
   adb shell "su -c 'ls /product/data-app/'"

   # 2. Ver el nombre exacto del .apk dentro de la carpeta elegida (ejemplo: Brújula):
   adb shell "su -c 'ls /product/data-app/MIUICompassGlobal/'"

   # 3. Restaurar instalando el APK original y limpiando el archivo temporal:
   adb shell "su -c 'cp /product/data-app/MIUICompassGlobal/MIUICompassGlobal.apk /data/local/tmp/app.apk && chmod 644 /data/local/tmp/app.apk && pm install /data/local/tmp/app.apk && rm -f /data/local/tmp/app.apk'"
   ```
   *(Cambia `MIUICompassGlobal/MIUICompassGlobal.apk` por cualquier otra app disponible, por ejemplo `MiuiScanner/MiuiScanner.apk` para Escáner o `GoogleNews_arm64_xxhdpi/GoogleNews_arm64_xxhdpi.apk` para Google News).*

3. **Apps comerciales / de terceros (sección `1.2`, como Netflix, Spotify, Facebook, TikTok, etc.):**
   Se reinstalan limpias y actualizadas directamente desde **Google Play Store**.

4. **Rehabilitar los 2 servicios MediaTek de voz deshabilitados:**
   ```powershell
   adb shell "su -c 'pm enable com.mediatek.voicecommand && pm enable com.mediatek.voiceunlock'"
   ```

### 5.2. Revertir ajustes, módulos y compilación ART

* **Revertir ajustes de sistema, 5G, bloqueo PAI y guardián Extra (`traced`, `misight`, ahorro 5G, `block_pai_hos4.sh`, `hos4_extra_clean_persist.sh`, `AdServices` y marcadores):** ejecutar **[02_revertir_optimizaciones_hos4_eea.ps1](scripts/02_revertir_optimizaciones_hos4_eea.ps1)** y reiniciar *(para revertir además `MIS`, Antivirus, `XMSF`, Grupo 2C/`ARCore`, providers de `SecurityCenter` y AdGuard DNS, usa la **opción `E -> 8`** del menú o `-OnlyRevertExtraClean`)*.
* **Desactivar o quitar cualquier módulo KSU:** desde **KernelSU Next → Módulos** y reiniciar.
* **Restablecer compilación ART de una app (vuelve al perfil estándar de Android):**
  ```powershell
  adb shell "su -c 'cmd package compile --reset <nombre.del.paquete>'"
  ```

---

## Agradecimientos y créditos

* Agradecimiento especial a **[NEESCHAL-3](https://github.com/NEESCHAL-3)** por su excelente trabajo en el **[Kernel EVONIX](https://github.com/NEESCHAL-3/EVONIX-Kernel/)** ([`EVONIX-V4.6.1-HyperOS-KSU-SUSFS-rodin.zip`](https://github.com/NEESCHAL-3/EVONIX-Kernel/releases/download/v4.6.1/EVONIX-V4.6.1-HyperOS-KSU-SUSFS-rodin.zip)) y el recovery **OrangeFox para POCO X7 Pro (`rodin`)** ([repositorio en GitHub](https://github.com/NEESCHAL-3/OrangeFox-rodin-source/) · [build HyperOS 4 en Telegram](https://t.me/PocoX7ProNepalChat/93841)). Puedes ver todos sus proyectos y lanzamientos en su perfil de GitHub: **[github.com/NEESCHAL-3](https://github.com/NEESCHAL-3)**.
* Agradecimiento a los desarrolladores y mantenedores del ecosistema root, módulos y mods utilizados en este entorno: **[KernelSU Next](https://github.com/KernelSU-Next/KernelSU-Next)**, **[Hybrid Mount](https://github.com/Hybrid-Mount/meta-hybrid_mount)** (`Hybrid-Mount`), **[Zygisk Next](https://github.com/Dr-TSNG/ZygiskNext)** (`Dr-TSNG` / LSPosed Developers), **[SUSFS-FOR-KERNELSU](https://github.com/sidex15/susfs4ksu-module)** (`sidex15` & `simonpunk`), **[HMA-OSS](https://github.com/frknkrc44/HMA-OSS/)** (`frknkrc44`), **[Mods Center](https://gitlab.com/mods-center)** ([Telegram](https://t.me/kashis_cringey_stuffs) — `DisableApkVerification` y mods de interfaz para HyperOS 4) y **[`rushiranpise/sorry-google`](https://github.com/rushiranpise/sorry-google)** (APKs placeholder vacíos `v6.7` para `verifier`, `safetycore` y `contactkeys`).
