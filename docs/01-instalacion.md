# 1. Instalación paso a paso

Probado en **Ubuntu 26.04 x86_64**. Los comandos asumen `sudo` disponible y una partición con espacio en `/opt`.

---

## 1.1 Dependencias del sistema

Swift necesita cabeceras de desarrollo y bibliotecas que Ubuntu no trae por defecto:

```bash
sudo apt update
sudo apt install -y \
  build-essential binutils git curl wget unzip \
  libc6-dev libcurl4-openssl-dev libedit2 libffi-dev \
  libgcc-13-dev libstdc++-13-dev libncurses-dev libsqlite3-dev \
  libxml2-dev libz3-dev pkg-config tzdata zlib1g-dev
```

> Si tu Ubuntu trae otra versión de GCC, ajusta `libgcc-13-dev` / `libstdc++-13-dev` a la que corresponda
> (`apt-cache search libgcc-.*-dev`).

Para la parte de dispositivo (USB, logs, instalación) hacen falta las herramientas de libimobiledevice:

```bash
sudo apt install -y libimobiledevice-utils ideviceinstaller ifuse
```

---

## 1.2 Swift 6.4.4 con Swiftly

### Opción A — Swiftly normal

```bash
curl -O https://download.swift.org/swiftly/linux/swiftly-x86_64.tar.gz
tar xzf swiftly-x86_64.tar.gz
./swiftly init --quiet-shell-followup \
  --assume-yes \
  --skip-install \
  --toolchain 6.4.4 \
  --verbose
```

Swiftly instala todo en `~/.local/share/swiftly` y los toolchains en `~/.local/share/swiftly/toolchains`.
Si `/home` es pequeño, mueve el directorio de toolchains a otra partición (opción B).

### Opción B — instalación manual en `/opt` (la usada en esta guía)

Útil cuando `/home` no tiene espacio suficiente. Se descarga el tarball oficial, se extrae en `/opt`
y se registra a mano en la configuración de Swiftly.

```bash
# 1) Descargar el toolchain (1,1 GB)
mkdir -p /opt/swiftly/downloads
curl -4 -L -C - --retry 20 --retry-all-errors --retry-delay 3 \
  --connect-timeout 20 --speed-time 60 --speed-limit 1024 \
  -o /opt/swiftly/downloads/swift-6.4.4.tar.gz \
  https://download.swift.org/swift-6.4.4-release/ubuntu2604/swift-6.4.4-RELEASE/swift-6.4.4-RELEASE-ubuntu26.04.tar.gz

# 2) Verificar y extraer
gzip -t /opt/swiftly/downloads/swift-6.4.4.tar.gz
sudo mkdir -p /opt/swiftly/toolchains
sudo chown -R "$USER":"$USER" /opt/swiftly
tar xzf /opt/swiftly/downloads/swift-6.4.4.tar.gz -C /opt/swiftly/toolchains

# 3) Swiftly espera el toolchain en toolchains/<versión>
ln -sfn swift-6.4.4-RELEASE-ubuntu26.04 /opt/swiftly/toolchains/6.4.4

# 4) Comprobar que el toolchain funciona
/opt/swiftly/toolchains/6.4.4/usr/bin/swift --version
# Swift version 6.4.4 (swift-6.4.4-RELEASE)
```

Instala Swiftly y crea su entorno:

```bash
# binario de Swiftly
sudo mkdir -p /opt/swiftly/bin
sudo install -m 0755 swiftly /opt/swiftly/bin/swiftly
```

`/opt/swiftly/env.sh`:

```bash
export SWIFTLY_HOME_DIR='/opt/swiftly'
export SWIFTLY_BIN_DIR="$HOME/.local/share/swiftly/bin"
export SWIFTLY_TOOLCHAINS_DIR='/opt/swiftly/toolchains'

# Remove SWIFTLY_BIN_DIR from PATH if present, then prepend it
PATH="${PATH//:$SWIFTLY_BIN_DIR/}"
PATH="${PATH/#$SWIFTLY_BIN_DIR:/}"
export PATH="$SWIFTLY_BIN_DIR:$PATH"
```

`/opt/swiftly/config.json` (registro manual del toolchain):

```json
{
  "platform": {
    "nameFull": "ubuntu26.04",
    "name": "ubuntu2604",
    "namePretty": "Ubuntu 26.04"
  },
  "version": "1.2.0",
  "installedToolchains": ["6.4.4"],
  "inUse": "6.4.4"
}
```

Activa el toolchain y crea los *shims*:

```bash
. /opt/swiftly/env.sh
swiftly link --assume-yes
swiftly use 6.4.4 --global-default --assume-yes

swift --version   # Swift version 6.4.4
swiftly list      # Swift 6.4.4 (in use) (default)
```

### Persistir el entorno

```bash
echo '. /opt/swiftly/env.sh' >> ~/.bashrc

# Para todos los usuarios / shells de login
printf '%s\n' '# Swiftly' '[ -f /opt/swiftly/env.sh ] && . /opt/swiftly/env.sh' \
  | sudo tee /etc/profile.d/swiftly.sh
sudo chmod 644 /etc/profile.d/swiftly.sh
```

Abre una terminal nueva (o `hash -r`) para que `swift` esté en el `PATH`.

---

## 1.3 xtool 1.25.0

```bash
curl -fL -o /tmp/xtool.AppImage \
  https://github.com/xtool-org/xtool/releases/download/1.25.0/xtool-x86_64.AppImage

chmod +x /tmp/xtool.AppImage
/tmp/xtool.AppImage --version

sudo install -m 0755 /tmp/xtool.AppImage /usr/local/bin/xtool
xtool --version   # xtool 1.25.0
```

> **No uses 1.24.0**: el login con contraseña devuelve `HTTP 503` desde `gsa.apple.com`
> (issues [#510](https://github.com/xtool-org/xtool/issues/510) y
> [#523](https://github.com/xtool-org/xtool/issues/523)). 1.25.0 incluye el arreglo.

---

## 1.4 Descargar Xcode (.xip)

El `.xip` se usa **solo** para extraer los SDKs de Apple; no hace falta macOS ni Xcode instalado.

1. Entra en <https://developer.apple.com/download/all/?q=Xcode> con tu Apple ID.
2. Descarga `Xcode_27.1.xip` (1,9 GB) y acepta la licencia.
3. Guárdalo en una ruta con espacio, por ejemplo `/opt/Xcode_27.1.xip`.

Verifica que el archivo está completo:

```bash
file /opt/Xcode_27.1.xip
# Xcode_27.1.xip: xar archive compressed TOC: ...
```

---

## 1.5 Instalar el Darwin SDK (slim)

El SDK se instala por defecto en `~/.swiftpm/swift-sdks`. Para no llenar `/home`, redirígelo a `/opt`
con un enlace simbólico **antes** de instalar:

```bash
sudo mkdir -p /opt/xtool-sdk/swift-sdks
sudo chown -R "$USER":"$USER" /opt/xtool-sdk

mkdir -p ~/.swiftpm
ln -sfn /opt/xtool-sdk/swift-sdks ~/.swiftpm/swift-sdks

xtool sdk install --slim /opt/Xcode_27.1.xip
```

Tarda un rato: descarga las herramientas auxiliares (OpenAppleMacros, Darwin tools) y extrae los SDKs.
Al terminar verás:

```
- iPhoneOS27.1.sdk
- iPhoneSimulator27.1.sdk
- MacOSX27.0.sdk
[Writing metadata]
```

Comprueba:

```bash
xtool sdk status
# Darwin SDK is installed
#   Path: .../darwin.artifactbundle
#   Flavor: slim
#   Version: epoch=4,darwinTools=1.1.0,oam=1.4.1

swift sdk list
# darwin
```

> **slim** no se puede actualizar en el lugar (`xtool sdk update` no aplica). Para actualizar, borra
> `~/.swiftpm/swift-sdks/darwin.artifactbundle` y vuelve a instalar desde un `.xip` nuevo.
> **normal** ocupa >15 GB porque incluye una copia completa de `Xcode.app`.

---

## 1.6 Login con Apple ID

```bash
xtool auth login --username TU_APPLE_ID --mode password
```

El comando es **interactivo**: pide la contraseña y el código 2FA. Escríbelos en la terminal,
nunca en un chat ni en un script.

- Modo `0` (API Key) requiere Apple Developer Program de pago.
- Modo `1` (Password) funciona con cualquier Apple ID.

Resultado esperado:

```
Logged in.
- Apple ID: TU_APPLE_ID
- Team ID: XXXXXXXXXX
- Token expiry: ...
```

Verifica en cualquier momento:

```bash
xtool auth status
```

---

## 1.7 Comprobar el dispositivo

Con el iPhone conectado por USB y desbloqueado:

```bash
xtool devices
# iPhone de <nombre> [usb]: <UDID>

# Alternativa con libimobiledevice
idevice_id -l
```

Si no aparece, revisa:

```bash
sudo apt install -y usbmuxd
sudo systemctl restart usbmuxd
```

Y acepta el diálogo **"Confiar en este ordenador"** en el iPhone.

---

Siguiente: [Primer proyecto](02-primer-proyecto.md)
