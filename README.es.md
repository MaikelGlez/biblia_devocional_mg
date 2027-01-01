# Bible Devotional MG

[English](./README.md) | **Español**

Este es un proyecto para leer y reflexionar sobre la Palabra de Dios.

## Características

- Integración con cuatro versiones bíblicas de dominio público o de licencia libre:
  - **Reina Valera Gómez (RVG)** — español, CC BY-NC-ND 4.0
  - **Jubilee Bible 2000 (JUB)** — inglés, uso gratuito no comercial
  - **Updated King James Version (UKJV)** — inglés, dominio público
  - **新標點和合本神版 (CUV, Shen Edition, Tradicional)** — chino, dominio público
- Cien por ciento gratis, sin anuncios ni funciones premium.
- Disponible para Android y Linux.
- Minimalista pero no simple.
- Búsqueda en tiempo real.
- Capacidad de fijar versículos.
- Capacidad de adaptarse a cualquier tamaño o posición de pantalla.
- Modos claro y oscuro.
- Modo sin distracción.

## Capturas de pantalla
![Temas: Claro/Oscuro](screenshots/captura1.png)
![Navegación fácil](screenshots/captura2.png)
![Búsqueda en tiempo real](screenshots/captura3.png)
![Versículos fijados](screenshots/captura4.png)

## Hoja de ruta

- **Versión 1.9.0:** Solo el texto de la Reina Valera Gómez (RVG), con interfaz en español.
- **Versión 2.0.0:** Añadir Jubilee Bible 2000 (JUB) y Updated King James Version (UKJV), además de una opción de interfaz en inglés.
- **Versión 2.2.0:** Añadir 新標點和合本神版 (Chinese Union Version, Shen Edition, Traditional), además de una opción de interfaz en chino.

## Instalación

- **Android**: descarga el APK desde [GitHub Releases](https://github.com/MaikelGlez/biblia_devocional_mg/releases/latest).
  - `BibliaDevocionalMG-<version>-universal.apk` funciona en cualquier dispositivo Android.
  - `BibliaDevocionalMG-<version>-arm64-v8a.apk` es más pequeño y solo para móviles modernos de 64 bits.
- **Linux**: descarga el tar.gz desde la misma página de [Releases](https://github.com/MaikelGlez/biblia_devocional_mg/releases/latest).

## Preguntas frecuentes

- **¿Cuál es el nombre de la aplicación?**
  La aplicación se llama "Biblia devocional MG". Solo se la llama "Biblia MG" cuando se requiere un nombre corto. Las letras "MG" no se refieren al nombre de ninguna versión bíblica contenida en el proyecto, sino a las iniciales del nombre del creador de la aplicación (MG = Maikel González).
  
- **¿Por qué estas versiones bíblicas y no otras?**
  Nuestra idea es crear una aplicación de lectura bíblica devocional que alcance al mayor número posible de personas, sin convertirla en una lista interminable de biblias y diversos idiomas. Por eso se incluyen Biblias en español (porque es el idioma del autor), inglés (por ser el idioma más difundido y segundo idioma de muchas personas) y chino (por ser el idioma más hablado, aunque su uso se concentre principalmente en China).

  Las Biblias usadas en esta aplicación han supuesto un intenso trabajo, debido a que las editoriales protegen sus versiones bíblicas con derechos de autor que impiden su distribución. Eso hace casi imposible la creación de un software como e-Sword.

  Las cuatro versiones incluidas en la aplicación son de dominio público o se distribuyen bajo licencias que permiten su uso gratuito sin necesidad de permisos de una editorial. Esto mantiene la aplicación completamente gratuita.

- **¿Por qué no incluye la aplicación una función de lectura en voz alta?**
  La lectura en voz alta depende por completo del motor de voz (TTS) que cada dispositivo trae instalado, no de un reproductor propio de la aplicación. Esa dependencia externa hace que la función falle en la gran mayoría de los casos:

  En Android, el motor tiene un límite de caracteres por llamada que un capítulo completo supera y devuelve un error silencioso; algunos fabricantes (como Samsung) usan motores de voz propios con pausas interminables. En otros dispositivos el motor no está instalado o no arranca.

  En Android 4.4.4 (API 19) el plugin falla directamente al inicializarse porque usa métodos que solo existen desde API 21. En Linux el plugin no tiene soporte, por lo que la función no está disponible en absoluto.

  Ninguno de estos problemas se resuelve desde el código de la aplicación, porque están en la capa del sistema operativo y del fabricante. La función fallaba aproximadamente el 90 % de las veces en Android, así que se decidió retirarla: una función que no funciona genera más frustración que su ausencia.

- **¿Usaste IA para desarrollar el proyecto?**
  Sí, de forma extensiva. Mi base en Flutter es limitada y la IA ha sido clave para construir, probar y documentar la aplicación, siempre bajo mi dirección y revisión.

- **¿Usaste IA para desarrollar el proyecto?**
  Sí, para todo. Mi conocimiento de Flutter es extremadamente básico. Sin IA casi nada podría hacer. Perdón si mi honestidad hiere a algunos.

## Licencia

Este proyecto se distribuye bajo la **Licencia PolyForm Noncomercial 1.0.0**, con un requisito adicional de notificación.

- Puedes usar, estudiar y modificar el código para fines no comerciales.
- **No puedes vender** el código ni usarlo con fines comerciales.
- Los textos bíblicos de terceros incluidos en esta aplicación están regidos por sus propias licencias. Consulta [NOTICE.md](./NOTICE.md) para los avisos y atribuciones completos.

Esto es solo un resumen. Los términos legales vinculantes están en el archivo [LICENSE.md](./LICENSE.md).

## Contacto

- Autor: Maikel González Guadarrama ([@MaikelGlez](https://github.com/MaikelGlez))
- Correo: maikel.glez.guad@gmail.com
- Repositorio: https://github.com/MaikelGlez/biblia_devocional_mg