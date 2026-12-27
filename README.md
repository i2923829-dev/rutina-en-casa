# Rutina para mi amor

Aplicación de entrenamiento de 2 días a la semana: **lunes: Torso y Core** y **miércoles: Piernas y Glúteos**. Incluye versión web en un solo archivo (`rutina_en_casa.html`) y aplicación Android instalable (APK) con logo de corazón con los colores de la bandera de Bolivia y las iniciales **I+M**.

## Descargar la app para Android

Descarga el APK directamente:

- **[Descargar RutinaParaMiAmor-v1.1.0.apk](https://github.com/i2923829-dev/rutina-en-casa/releases/download/v1.1.0/RutinaParaMiAmor-v1.1.0.apk)**
- [Ver la última versión publicada](https://github.com/i2923829-dev/rutina-en-casa/releases/latest)
- Requisitos: Android 6.0 o superior y conexión a internet para enviar el resumen final.

Al abrir el APK por primera vez, Android pedirá permitir la instalación de aplicaciones de origen desconocido; es lo normal al instalar una app descargada fuera de Play Store. La rutina, el Coach IA, el calendario y el progreso funcionan dentro de la app; internet se usa para cargar las fuentes y enviar el resumen y la opinión a Formspree.

## Características

- **Calendario real:** solo se pueden marcar los ejercicios del día actual; el resto de días quedan bloqueados o en modo lectura.
- **Progreso por fecha:** los ejercicios completados se guardan por día y el calendario muestra las sesiones completadas.
- **Coach IA local:** al completar los 4 ejercicios del día se abre un check-in de 5 preguntas adaptativo que analiza la sesión.
- **Evaluación por ejercicio:** esfuerzo percibido, si lo repetiría y favorito del día.
- **Cuadro de mejora:** valoración de la app, categoría y sugerencia escrita.
- **Resumen de sesión:** análisis, evaluación, respuestas y sugerencia, consultable desde el calendario.
- **Extras:** temporizador de descanso flotante, plan semanal y estadísticas del mes.
- **Formspree:** al finalizar la sesión se envía el resumen y la opinión para ayudar a mejorar la aplicación. Si falla el envío, los datos siguen guardados en el dispositivo y se puede reintentar.

## Uso en navegador

Abre `rutina_en_casa.html` directamente en un navegador moderno o sírvelo con cualquier servidor estático.

No necesita instalación, backend propio ni dependencias obligatorias. La tipografía usa Google Fonts con fuentes de respaldo del sistema.

## Compilar el APK

El proyecto Android está en `android/` y usa una WebView que empaqueta `rutina_en_casa.html` como asset. No usa Gradle ni dependencias externas de AndroidX.

Requisitos:

- JDK 17 (`JAVA_HOME`)
- Android SDK con `platforms;android-34` y `build-tools;34.0.0` (`ANDROID_HOME`)
- Keystore de firma en `.signing/rutina-en-casa-release.jks` y contraseña en `.signing/keystore-password.txt` (carpeta ignorada por Git; guarda una copia de seguridad)

```powershell
powershell -ExecutionPolicy Bypass -File android\build-apk.ps1 -VersionName 1.1.0 -VersionCode 2
```

El APK firmado se genera en `dist/RutinaParaMiAmor-v1.1.0.apk`.

## Privacidad

El progreso, las respuestas y las evaluaciones se guardan en `localStorage` de este dispositivo. Al finalizar una sesión, el resumen se envía a Formspree para recibir la opinión y mejorar la app.
