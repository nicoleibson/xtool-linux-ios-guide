# 4. Chuleta de comandos

## Ciclo diario

```bash
# compilar + firmar + instalar en el iPhone (USB, desbloqueado)
cd MiApp && xtool dev

# solo compilar
xtool dev build

# build release
xtool dev run --configuration release

# proyecto nuevo
xtool new MiApp

# proyecto nuevo sin ejecutar setup
xtool new MiApp --skip-setup
```

## Estado y diagnóstico

```bash
xtool --version
xtool auth status
xtool sdk status
xtool devices
swift --version
swiftly list
swift sdk list
```

## Apple ID

```bash
# login interactivo (contraseña + 2FA en la terminal)
xtool auth login --username TU_APPLE_ID --mode password

# setup completo: login + verificación del SDK
xtool setup

# cerrar sesión
xtool auth logout
```

## SDK de Darwin

```bash
# instalar desde Xcode.xip (slim, recomendado)
xtool sdk install --slim /ruta/a/Xcode.xip

# instalación normal (incluye Xcode.app, >15 GB)
xtool sdk install /ruta/a/Xcode.xip

# estado / eliminación
xtool sdk status
xtool sdk remove
```

## Dispositivo (libimobiledevice)

```bash
idevice_id -l                       # UDIDs conectados
ideviceinfo -k ProductVersion       # versión de iOS
idevicesyslog                       # log del sistema en vivo
idevicesyslog | grep -i MiApp       # filtrar por app
ideviceinstaller -l                 # apps instaladas
sudo systemctl restart usbmuxd      # reiniciar capa USB
```

## SSH por USB (opcional)

```bash
iproxy 2222 22                      # tuneliza el puerto 22 del iPhone a localhost:2222
ssh -p 2222 mobile@localhost        # shell en el iPhone
```

## Rutas habituales

| Qué | Ruta |
|---|---|
| Toolchains Swift | `/opt/swiftly/toolchains/<versión>` |
| Entorno Swiftly | `/opt/swiftly/env.sh` |
| Swiftly config | `/opt/swiftly/config.json` |
| Shims de Swift | `~/.local/share/swiftly/bin` |
| SDK de Darwin | `~/.swiftpm/swift-sdks/darwin.artifactbundle` |
| xtool | `/usr/local/bin/xtool` |
| Apps instaladas (iOS) | `/var/containers/Bundle/Application/<UUID>/` |

## Límites de la cuenta gratuita

| Concepto | Valor |
|---|---|
| Validez del perfil | 7 días |
| Apps simultáneas | 3 |
| Certificados de desarrollo activos | 1 |
| Confiar en el desarrollador | Obligatorio tras cada firma |
| Coste | 0 € |

## Errores frecuentes → arreglo

| Error | Arreglo |
|---|---|
| `HTTP 503` en el login | Actualizar xtool a 1.25.0+ |
| `Input cannot be empty` | Escribir el Apple ID en el prompt |
| `DeviceOSVersionTooLow` | `.iOS(.v15)` en `Package.swift` |
| La app se cierra sin aviso | Confiar en el perfil en Ajustes |
| `not valid: 0xe8008025` | Idem: perfil no confiable |
| `No Darwin SDK configured` | `xtool sdk install --slim Xcode.xip` |
| `Waiting for device...` | Desbloquear, confiar, `systemctl restart usbmuxd` |
| `No installed toolchains match` | `swiftly link` + revisar `config.json` |

## Instalación completa en una pantalla

```bash
# 1) dependencias
sudo apt install -y build-essential git curl libc6-dev libcurl4-openssl-dev \
  libedit2 libffi-dev libgcc-13-dev libstdc++-13-dev libncurses-dev \
  libsqlite3-dev libxml2-dev libz3-dev pkg-config tzdata zlib1g-dev \
  libimobiledevice-utils ideviceinstaller

# 2) Swift 6.4.4 (Swiftly)
curl -O https://download.swift.org/swiftly/linux/swiftly-x86_64.tar.gz
tar xzf swiftly-x86_64.tar.gz
./swiftly init --assume-yes --skip-install --toolchain 6.4.4 --quiet-shell-followup

# 3) xtool 1.25.0
curl -fL -o /tmp/xtool.AppImage \
  https://github.com/xtool-org/xtool/releases/download/1.25.0/xtool-x86_64.AppImage
sudo install -m 0755 /tmp/xtool.AppImage /usr/local/bin/xtool

# 4) SDK de Darwin (slim)
xtool sdk install --slim /ruta/a/Xcode_27.1.xip

# 5) login (interactivo)
xtool auth login --username TU_APPLE_ID --mode password

# 6) primera app
xtool new MiApp && cd MiApp && xtool dev
```
