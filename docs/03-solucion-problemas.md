# 3. Solución de problemas

Errores reales encontrados durante la puesta a punto, con su causa y su arreglo.

---

## 3.1 Login: `HTTP 503` desde `gsa.apple.com`

```
Error: POST https://gsa.apple.com/grandslam/GsService2 failed: HTTP 503
```

**Causa:** bug de xtool en la versión **1.24.0** al construir la petición de login. No es la contraseña,
ni el 2FA, ni tu red: Apple rechaza la petición antes de evaluar credenciales.

**Arreglo:** actualiza a **1.25.0** o superior.

```bash
curl -fL -o /tmp/xtool.AppImage \
  https://github.com/xtool-org/xtool/releases/download/1.25.0/xtool-x86_64.AppImage
chmod +x /tmp/xtool.AppImage
sudo install -m 0755 /tmp/xtool.AppImage /usr/local/bin/xtool
xtool --version
```

Referencias: [#510](https://github.com/xtool-org/xtool/issues/510), [#523](https://github.com/xtool-org/xtool/issues/523).

Si aun con 1.25.0 vuelve el 503:

- Reintenta más tarde (Apple devuelve 503 de forma intermitente).
- Prueba otra red/IP de salida (el 503 también aparece por reputación de IP).
- Revisa si hay una versión más nueva: <https://github.com/xtool-org/xtool/releases>.

> El certificado de `gsa.apple.com` es propio de Apple y `curl` en Linux puede marcarlo como
> "self-signed certificate in certificate chain". Es normal y **no** es la causa del 503:
> xtool usa su propio almacén de confianza.

---

## 3.2 `Error: Input cannot be empty`

Ocurre cuando el prompt del Apple ID se deja vacío y se pulsa Enter. Relanza el login y escribe el email:

```bash
xtool auth login --username TU_APPLE_ID --mode password
```

---

## 3.3 `DeviceOSVersionTooLow` al instalar

```
Error: StatusError(... deviceOsVersionTooLow ... Have 15.8.7; need 17.0)
```

**Causa:** `Package.swift` declara `.iOS(.v17)` (valor por defecto de la plantilla).

**Arreglo:** baja la versión mínima a la del dispositivo:

```swift
platforms: [
    .iOS(.v15),
    .macOS(.v14),
],
```

Vuelve a ejecutar `xtool dev`. Puedes comprobar el valor que quedó en el bundle:

```bash
plutil -p /var/containers/Bundle/Application/<UUID>/MiApp.app/Info.plist | grep MinimumOSVersion
```

---

## 3.4 La app se cierra al instante y sin mensajes

Síntoma: icono genérico, al tocar el icono la app no abre y **no aparece ningún aviso**.

Diagnóstico con el log del sistema:

```bash
idevicesyslog | grep -i -E 'amfid|MiApp'
```

Salida típica:

```
amfid: /private/var/containers/Bundle/Application/<UUID>/MiApp.app/MiApp not valid:
       0xe8008025: The user did not explicitly trust the provisioning profile.
```

**Causa:** el perfil de desarrollador está instalado pero no marcado como confiable, así que `amfid`
mata el proceso antes de arrancar.

**Arreglo en el iPhone:**

1. **Ajustes → General → VPN y gestión de dispositivos**
2. **Apple Development: TU_APPLE_ID** → **Confiar** → **Confiar**
3. Abrir la app

Si esa pantalla está vacía, abre la app una vez (se cerrará) y vuelve a Ajustes: el perfil aparece
cuando hay una app que lo requiere.

Comprobación de que ya arranca:

```bash
idevicesyslog | grep -i MiApp
# ya no debe aparecer "not valid: 0xe8008025"
```

---

## 3.5 Pide revocar un certificado

```
The following certificates must be revoked:
- iOS Development: <nombre> (expires ...)
Continue? (yes/no):
```

**Causa:** con Apple ID gratuito solo puede existir **un certificado de desarrollo activo**.

Responde `yes`. Consecuencia: las apps firmadas con el certificado anterior dejan de abrirse hasta
que se vuelvan a firmar (por ejemplo, reejecutando `xtool dev` en cada proyecto).

Si el prompt aparece en un script sin terminal, se puede responder automáticamente:

```bash
printf 'yes\n' | xtool dev
```

---

## 3.6 `Waiting for device to be connected...` se queda colgado

1. Comprueba que el iPhone está desbloqueado y con el diálogo **Confiar** aceptado.
2. Verifica que el dispositivo es visible:

   ```bash
   idevice_id -l
   xtool devices
   ```

3. Reinicia el servicio de USB:

   ```bash
   sudo systemctl restart usbmuxd
   ```

4. Prueba otro cable/puerto (los cables solo-carga no sirven).

Si estás usando SSH por USB con `iproxy`, recuerda que `iproxy 2222 22` debe seguir corriendo en otra
terminal; si murió, `pkill iproxy && iproxy 2222 22`.

---

## 3.7 `xtool sdk status` dice que falta el SDK

```
No Darwin SDK configured. Please run `xtool setup`.
```

Comprueba la ruta que usa SwiftPM:

```bash
ls -la ~/.swiftpm/swift-sdks
xtool sdk status
swift sdk list
```

Si instalaste el SDK en otra partición con un enlace simbólico, el enlace debe existir **antes** de
instalar y apuntar a la carpeta que contiene `darwin.artifactbundle`:

```bash
ln -sfn /opt/xtool-sdk/swift-sdks ~/.swiftpm/swift-sdks
```

Si el bundle quedó corrupto o a medias, bórralo y reinstala:

```bash
rm -rf ~/.swiftpm/swift-sdks/darwin.artifactbundle
xtool sdk install --slim /ruta/a/Xcode_27.1.xip
```

---

## 3.8 Poco espacio en disco

- El SDK **normal** incluye una copia completa de `Xcode.app` (>15 GB). Usa `--slim` (3,3 GB).
- El SDK **slim no se puede actualizar en el lugar**: `xtool sdk update` no aplica. Hay que borrar el
  bundle y reinstalar desde un `.xip` nuevo.
- Mueve toolchains y SDK a `/opt` con enlaces simbólicos (ver [instalación](01-instalacion.md)).

---

## 3.9 Swiftly no reconoce el toolchain instalado a mano

```
Error: No installed toolchains match "6.4.4"
```

Swiftly espera que el toolchain esté en `$SWIFTLY_TOOLCHAINS_DIR/<versión>` y que esa versión figure en
`config.json`. Con una extracción manual:

```bash
# el directorio debe llamarse exactamente como la versión
ln -sfn swift-6.4.4-RELEASE-ubuntu26.04 /opt/swiftly/toolchains/6.4.4

# config.json debe incluir la versión en installedToolchains y en inUse
. /opt/swiftly/env.sh
swiftly link --assume-yes
swiftly use 6.4.4 --global-default --assume-yes
```

Si Swiftly dice `Could not load swiftly's configuration file at .../config.json`, revisa que
`SWIFTLY_HOME_DIR` apunte al directorio correcto (`/opt/swiftly` en esta guía).

---

## 3.10 Descargas grandes que se cortan

`curl` con reintentos y reanudación, útil para el `.xip` y el tarball de Swift:

```bash
curl -4 -L -C - --retry 50 --retry-all-errors --retry-delay 3 \
  --connect-timeout 20 --speed-time 60 --speed-limit 1024 \
  -o archivo.tar.gz URL
```

Verifica siempre antes de extraer:

```bash
gzip -t archivo.tar.gz && echo OK
sha256sum archivo.tar.gz   # compara con el .sha256 oficial
```

---

## 3.11 Depurar en el dispositivo

`idevicedebug` necesita la *DeveloperDiskImage* montada:

```
Could not start com.apple.developer.debugserver!
```

Alternativa sin imagen de desarrollo:

```bash
# 1) capturar log del sistema
idevicesyslog > /tmp/syslog.log &

# 2) lanzar la app (en un iPhone con jailbreak y uiopen instalado)
ssh mobile@localhost '/var/jb/usr/bin/uiopen --bundleid <BUNDLE_ID>'

# 3) filtrar
grep -i <MiApp> /tmp/syslog.log
```

En un iPhone con jailbreak, `log show` puede fallar por módulos de zsh mal firmados; usa `sh -c` o
`idevicesyslog` desde el PC.

---

## 3.12 Errores de zsh en el iPhone (jailbreak)

```
zsh: failed to load module `zsh/watch': dlopen(...): code signature invalid
```

Es un aviso del entorno del jailbreak, no afecta a los comandos. Puedes ignorarlo o usar `sh -c '...'`.

---

## 3.13 SwiftUI crashea en `dyld` en iOS 15: `SwiftUICore.framework`

Síntoma: la app compila e instala sin errores, pero al abrirla se cierra al instante. En
`idevicesyslog` aparece un fallo de `dyld`:

```
[application<...>:<pid>] Now flagged as pending exit for reason: launch failed
RBSProcessExitStatus| domain:dyld(6) code:1
```

Y en `/var/mobile/Library/Logs/CrashReporter/<App>-*.ips` o en el log:

```
Library not loaded: '/System/Library/Frameworks/SwiftUICore.framework/SwiftUICore'
```

**Causa:** con el SDK de iOS 27 y el `ld64.lld` de Swift 6.4, una app SwiftUI enlaza
`SwiftUICore.framework`, que no existe en iOS 15 (se separó de `SwiftUI` en iOS 18). Las
redirecciones `$ld$previous$` de Apple para versiones anteriores no se aplican y queda una
dependencia dura.

Comprobación sin llevar la app al iPhone:

```bash
llvm-objdump --macho --dylibs-used MiApp.app/MiApp | grep -i swiftui
# .../SwiftUICore.framework/SwiftUICore  <-- problema en iOS 15
```

**Arreglo:** usar **UIKit** en lugar de SwiftUI para apps destinadas a iOS 15 con este
toolchain. `Foundation`, `UIKit`, `CoreImage`, `AVFoundation` y `Network` enlazan sin problema.

