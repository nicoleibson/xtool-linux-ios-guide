# Compilar e instalar apps iOS desde Linux con xtool

Guía práctica y verificada para **compilar, firmar e instalar aplicaciones iOS en un iPhone desde Linux**, usando
[xtool](https://github.com/xtool-org/xtool) y una **cuenta Apple ID gratuita** (sin Apple Developer Program).

> Todo lo que aparece aquí se probó sobre **Ubuntu 26.04 (x86_64)** con **Swift 6.4.4**, **xtool 1.25.0**,
> **Darwin SDK slim** y un **iPhone 7 con iOS 15.8.7**.

---

## Índice

1. [Requisitos](#requisitos)
2. [Instalación paso a paso](docs/01-instalacion.md)
3. [Primer proyecto](docs/02-primer-proyecto.md)
4. [Solución de problemas](docs/03-solucion-problemas.md)
5. [Chuleta de comandos](docs/04-chuleta.md)

---

## Requisitos

| Componente | Versión probada | Notas |
|---|---|---|
| Linux | Ubuntu 26.04 x86_64 | Sirve cualquier distro reciente con glibc compatible con el toolchain de Swift |
| Swift | 6.4.4 | Instalado vía Swiftly |
| xtool | 1.25.0 | 1.24.0 tiene un bug de login (HTTP 503) |
| Xcode `.xip` | 27.1 | Solo se usa para extraer el SDK de Darwin, **no** requiere macOS |
| iPhone | iOS 15.8.7 | xtool soporta iOS 15+ |
| Cuenta | Apple ID gratuito | Perfil de 7 días, máximo 3 apps |

### Espacio en disco

El SDK de Darwin ocupa bastante. Números reales medidos:

| Elemento | Tamaño |
|---|---|
| `Xcode_27.1.xip` | 1,9 GB |
| Toolchain Swift 6.4.4 (tarball) | 1,1 GB |
| Swift 6.4.4 extraído | ~3 GB |
| Darwin SDK **slim** instalado | **3,3 GB** |
| Darwin SDK **normal** (con Xcode.app dentro) | >15 GB |

Recomendación: instala Swift y el SDK en `/opt` (o cualquier partición con ≥10 GB libres) y deja `/home` solo para el código.

---

## Resumen rápido

```bash
# 1. Swift 6.4.4 con Swiftly
curl -O https://download.swift.org/swift-6.4.4-release/ubuntu2604/swift-6.4.4-RELEASE/swift-6.4.4-RELEASE-ubuntu26.04.tar.gz
# ... (ver docs/01-instalacion.md)

# 2. xtool
curl -fL -o xtool.AppImage https://github.com/xtool-org/xtool/releases/download/1.25.0/xtool-x86_64.AppImage
sudo install -m 0755 xtool.AppImage /usr/local/bin/xtool

# 3. Darwin SDK (slim, sin credenciales)
xtool sdk install --slim /ruta/a/Xcode_27.1.xip

# 4. Login con Apple ID (interactivo: contraseña + 2FA)
xtool auth login --username TU_APPLE_ID --mode password

# 5. Proyecto y despliegue
xtool new MiApp && cd MiApp
xtool dev
```

---

## Aviso importante sobre la cuenta gratuita

Con un Apple ID gratuito **no** se usa el modo `API Key` (exige Apple Developer Program de pago).
Se usa `--mode password`, que emula un Mac virtual mediante APIs privadas y **Anisette Data** de un servicio de terceros.
Las credenciales solo se envían a Apple, pero es recomendable usar una cuenta secundaria.

Limitaciones reales:

- El **perfil caduca a los 7 días** → hay que volver a ejecutar `xtool dev`.
- Máximo **3 apps** instaladas simultáneamente.
- Apple permite **un certificado de desarrollo activo**: al firmar, xtool pedirá revocar el anterior.
- Hay que **confiar en el desarrollador** en el iPhone tras cada re-firma.

---

## Créditos y referencias

- [xtool](https://github.com/xtool-org/xtool) — compilación y firma de apps iOS desde Linux.
- [Swiftly](https://github.com/swiftlang/swiftly) — gestor de toolchains de Swift.
- [libimobiledevice](https://libimobiledevice.org/) — comunicación con dispositivos iOS (`idevicesyslog`, `ideviceinstaller`, `iproxy`).

## Licencia

MIT — ver [LICENSE](LICENSE).
