# MotoDash

Dashboard tipo CarPlay para moto, hecho a medida para iPhone. Oscuro, botones grandes y pensado para verlo de reojo con el móvil en el soporte.

**No es CarPlay.** Apple no permite que una app normal muestre CarPlay real en el iPhone. Esto es un panel propio con mapa, navegación, música, teléfono y WhatsApp.

## Qué incluye

- **Mapa grande en tiempo real** (Apple Maps) con tu posición y tráfico.
- **Reloj enorme** sobre el mapa y **velocímetro**.
- **Botón Navegar**: busca un destino y lo abre en la app que elijas (Apple Maps, Google Maps o Waze).
- **Barra lateral**: Spotify/Música, Teléfono y WhatsApp, con número favorito configurable.
- **Tema oscuro**, pantalla siempre encendida y sin barra de estado.
- **Ajustes** dentro de la app (engranaje).
- Guía para activar el **Enfoque de conducción** automáticamente con Atajos.

## Límites

- El mapa integrado es Apple Maps: Waze y Google Maps no se pueden incrustar; se abren como app externa al navegar.
- Spotify no se puede controlar dentro de la app sin su SDK: el botón abre Spotify. Apple Music igual.
- El Enfoque no se puede activar desde código; se hace con una automatización de Atajos (explicada en Ajustes).
- Firma con Apple ID gratis: caduca a los 7 días y ocupa 1 de los 3 espacios.

## Compilar sin Mac (GitHub Actions)

1. Crea una cuenta en GitHub y un repositorio **público** (por ejemplo `motodash`).
2. Sube **todo el contenido de esta carpeta**, incluida la carpeta oculta `.github`.
   - Si arrastras la carpeta al navegador, GitHub conserva las subcarpetas.
3. Entra en **Actions** → `Build MotoDash IPA` → espera el tick verde.
4. Abre la ejecución → **Artifacts** → descarga `MotoDash-ipa`.
5. Descomprime: dentro está `MotoDash.ipa`.
6. Instálalo con **Sideloadly** como siempre (arrastra el `.ipa`, elige el iPhone, Apple ID y Start).
7. Confía el perfil si hace falta: Ajustes → General → VPN y gestión de dispositivos.

Si cambias el código, haz commit y Actions genera un `.ipa` nuevo.

## Compilar en un Mac

```bash
brew install xcodegen
xcodegen generate
open MotoDash.xcodeproj
```

Selecciona tu equipo de firma y ejecuta en el iPhone.

## Enfoque automático

Atajos → Automatización → **+** → **App** → MotoDash → **Al abrirse** → acción **Definir Enfoque** → **Conducción** → *Hasta que lo desactive* → desactiva “Preguntar antes de ejecutar”.

## Seguridad

Configura la ruta antes de arrancar. No manipules la pantalla circulando.
