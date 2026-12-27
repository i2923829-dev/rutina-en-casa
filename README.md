# Rutina en Casa

Aplicación web de una sola página (`rutina_en_casa.html`) para seguir una rutina de entrenamiento de 2 días a la semana: **lunes: Torso y Core** y **miércoles: Piernas y Glúteos**.

## Características

- **Calendario real:** solo se pueden marcar los ejercicios del día actual; el resto de días quedan bloqueados o en modo lectura.
- **Progreso por fecha:** los ejercicios completados se guardan por día y el calendario muestra las sesiones completadas.
- **Coach IA local:** al completar los 4 ejercicios del día se abre un check-in de 5 preguntas adaptativo que analiza la sesión.
- **Evaluación por ejercicio:** esfuerzo percibido, si lo repetiría y favorito del día.
- **Cuadro de mejora:** valoración de la app, categoría y sugerencia escrita.
- **Resumen de sesión:** análisis, evaluación, respuestas y sugerencia, consultable desde el calendario.
- **Extras:** temporizador de descanso flotante, plan semanal y estadísticas del mes.
- **Formspree:** al finalizar la sesión se envía el resumen y la opinión para ayudar a mejorar la aplicación. Si falla el envío, los datos siguen guardados en el dispositivo y se puede reintentar.

## Uso

Abre `rutina_en_casa.html` directamente en un navegador moderno o sírvelo con cualquier servidor estático.

No necesita instalación, backend propio ni dependencias obligatorias. La tipografía usa Google Fonts con fuentes de respaldo del sistema.

## Privacidad

El progreso, las respuestas y las evaluaciones se guardan en `localStorage` de este dispositivo. Al finalizar una sesión, el resumen se envía a Formspree para recibir la opinión y mejorar la app.
