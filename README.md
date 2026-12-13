# RokuAddons

Aplicación Roku en desarrollo, construida con BrightScript y SceneGraph.

## Implementado en la rama de desarrollo

- Pantalla inicial y selección de perfiles, con nombres persistentes.
- Interfaz OLED con navegación lateral y selector de plataformas.
- Preferencias persistentes para los addons predeterminados.
- Instalación y administración básica de addons compatibles con el protocolo Stremio.
- Lectura de manifiestos, catálogos y fuentes HTTPS.
- Pantalla de detalles y reproductor SceneGraph para fuentes directas.
- Persistencia en Roku Registry de perfiles, preferencias, addons instalados y caché de catálogo.
- Pantalla de emparejamiento QR experimental.

## Pendiente antes de considerarla completa

- Diseño final de todas las pantallas, iconografía y logotipos de plataformas.
- Catálogos reales separados y clasificados por plataforma; la selección actual no realiza esa clasificación.
- Búsqueda global funcional.
- Integración real de TMDB y de los proveedores predeterminados; las opciones visuales no equivalen todavía a conectores funcionales.
- Flujo QR verificado de extremo a extremo. El mecanismo ECP usado por la página móvil requiere validación y no se considera confirmado.
- Compatibilidad de reproducción más amplia y pruebas en un Roku físico.
- Verificación de persistencia y recuperación de caché en dispositivo real.

## Estado

Esta rama contiene una compilación de desarrollo. La compilación CI comprueba sintaxis y empaquetado, pero no demuestra que todas las funciones estén completas ni que la aplicación haya sido validada en hardware Roku.

No integrar en `main` ni presentar los ZIP de prueba como versión final hasta cerrar los puntos pendientes y completar las pruebas.
