# 2. Primer proyecto

## 2.1 Crear el proyecto

```bash
cd ~/proyectos
xtool new HolaXt
```

`xtool new` ejecuta `xtool setup` si falta algo (login o SDK). Para saltarlo:

```bash
xtool new HolaXt --skip-setup
```

Estructura generada:

```
HolaXt/
├── Package.swift
├── xtool.yml
├── .gitignore
├── .bsp/
└── Sources/HolaXt/
    ├── HolaXtApp.swift
    └── ContentView.swift
```

- `xtool.yml` → configuración del bundle:

  ```yaml
  version: 1
  bundleID: com.example.HolaXt
  ```

- `Package.swift` → **aquí se define la versión mínima de iOS** (ver 2.2).

## 2.2 Ajustar la versión mínima de iOS

La plantilla genera `.iOS(.v17)`. Si tu iPhone tiene una versión anterior, la instalación falla con
`DeviceOSVersionTooLow`. Ajusta `Package.swift`:

```swift
// swift-tools-version: 6.0
import PackageDescription

let package = Package(
    name: "HolaXt",
    platforms: [
        .iOS(.v15),      // mínimo soportado por el dispositivo
        .macOS(.v14),
    ],
    products: [
        .library(name: "HolaXt", targets: ["HolaXt"]),
    ],
    targets: [
        .target(name: "HolaXt"),
    ]
)
```

xtool copia ese valor a `MinimumOSVersion` del `Info.plist` del bundle, así que es la única fuente de verdad.

## 2.3 Compilar e instalar

```bash
cd HolaXt
xtool dev
```

El comando hace todo el ciclo:

```
Building for debugging...
Build complete! (19.83 secs)
Waiting for device to be connected...
Installing to device: iPhone de <nombre> (udid: <UDID>)
[Unpacking app] 100%
[Preparing device] 100%
[Provisioning] 100%
[Signing] 100%
[Packaging] 100%
[Connecting] 100%
[Installing] 100%
[Verifying] 100%
```

Variantes útiles:

```bash
xtool dev run --configuration release   # build release
xtool dev run --udid <UDID>             # dispositivo concreto
xtool dev build                         # solo compilar, sin instalar
```

### Primera firma: revocación de certificado

Con Apple ID gratuito, Apple permite **un único certificado de desarrollo**. Si ya existe uno
(de otra herramienta o de una sesión anterior), xtool pregunta:

```
The following certificates must be revoked:
- iOS Development: <nombre> (expires ...)
Continue? (yes/no):
```

Responde `yes` para continuar. Las apps firmadas con el certificado revocado dejarán de abrirse
hasta volver a firmarlas.

## 2.4 Confiar en el desarrollador (obligatorio)

Tras instalar, iOS **mata la app al instante** hasta que el perfil se marque como confiable.
En el iPhone:

1. **Ajustes → General → VPN y gestión de dispositivos**
2. En *App de desarrollador*, toca **Apple Development: TU_APPLE_ID**
3. **Confiar** → **Confiar**
4. Abre la app

Si la pantalla de gestión de dispositivos está vacía, abre la app una vez (se cerrará) y vuelve a entrar:
el perfil aparece al haber una app que lo requiere.

## 2.5 Verificar que la app corre

```bash
# Procesos del dispositivo por SSH (requiere jailbreak o un shell en el iPhone)
ssh mobile@<ip-o-localhost> 'ps aux | grep -i HolaXt | grep -v grep'
```

Salida esperada:

```
mobile  13496  ...  /var/containers/Bundle/Application/<UUID>/HolaXt.app/HolaXt
```

O simplemente comprueba que la app queda abierta en pantalla.

## 2.6 Renovación cada 7 días

El perfil de una cuenta gratuita caduca a los **7 días**. Para renovarlo:

```bash
cd HolaXt && xtool dev
```

No hay que tocar nada más. Si Apple obliga a revocar el certificado, responde `yes`.

## 2.7 Icono de la app

La plantilla de `xtool new` **no incluye iconos**: en el iPhone se ve un icono genérico.
Para poner uno propio, añade un PNG y referéncialo con `iconPath` en `xtool.yml`
(la clave **debe** apuntar a un archivo `.png`, no a un `.appiconset`):

```yaml
version: 1
bundleID: com.example.HolaXt
iconPath: Sources/HolaXt/AppIcon.png
```

El PNG se copia a la raíz del bundle y se registra como `CFBundleIconFile`.
Otras claves útiles de `xtool.yml`:

| Clave | Uso |
|---|---|
| `bundleID` / `orgID` | Identificador del bundle |
| `product` | Producto de SwiftPM a empaquetar (si hay varios) |
| `infoPath` | `Info.plist` propio para fusionar |
| `entitlementsPath` | Entitlements adicionales |
| `resources` | Recursos extra a copiar |
| `extensions` | Extensiones de app (widgets, etc.) |

---

Siguiente: [Solución de problemas](03-solucion-problemas.md)
