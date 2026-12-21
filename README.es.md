# Bible Devotional MG

[English](./README.md) | **Español**

Este es un proyecto para leer y reflexionar sobre la Palabra de Dios. Ofrece una Biblia digital a quienes no tienen una física o prefieren leerla en formato digital.

## Características

- Integración con cuatro versiones bíblicas de dominio público o de licencia libre:
  - **Reina Valera Gómez (RVG)** — español, CC BY-NC-ND 4.0
  - **Jubilee Bible 2000 (JUB)** — inglés, uso gratuito no comercial
  - **Updated King James Version (UKJV)** — inglés, dominio público
  - **新標點和合本神版 (CUV, Shen Edition, Tradicional)** — chino, dominio público
- Cien por ciento gratis, sin anuncios ni funciones premium.
- Disponible para Android, Linux y Windows.
- Minimalista pero no simple.
- Búsqueda en tiempo real.
- Capacidad de fijar versículos.
- Capacidad de adaptarse a cualquier tamaño o posición de pantalla.
- Modos claro y oscuro.
- Respuesta táctil para zoom, modo sin distracción y cambio de capítulos.

## Hoja de ruta

- **Versión 1.0.0:** Solo el texto de la Reina Valera Gómez (RVG), con interfaz en español.
- **Versión 2.0:** Añadir Jubilee Bible 2000 (JUB) y Updated King James Version (UKJV), además de una opción de interfaz en inglés.
- **Versión 3.0:** Añadir 新標點和合本神版 (Chinese Union Version, Shen Edition, Traditional), además de una opción de interfaz en chino.

## Instalación

- **Android**: descarga desde Play Store.
- **Windows**: descarga desde https://github.com/MaikelGlez/biblia_devocional_mg
- **Linux**: disponible en https://github.com/MaikelGlez/biblia_devocional_mg

## Preguntas frecuentes

- **¿Por qué no está disponible para iOS o Mac?**
  Porque requiere tener una Mac y un iPhone, y yo no los tengo. Además, se necesita pagar una cuenta de desarrollador, lo cual no puedo hacer desde mi país (Cuba). Si en un futuro pudiera superar estas barreras, con gusto crearé una versión para estos sistemas.

- **¿Por qué estas versiones bíblicas y no otras?**
  Nuestra idea es crear una aplicación de lectura bíblica devocional que alcance al mayor número posible de personas, sin convertirla en una lista interminable de biblias y diversos idiomas. Por eso se incluyen Biblias en español (porque es el idioma del autor), inglés (por ser el idioma más difundido y segundo idioma de muchas personas) y chino (por ser el idioma más hablado, aunque su uso se concentre principalmente en China).

  Las Biblias usadas en esta aplicación han supuesto un intenso trabajo, debido a que las editoriales protegen sus versiones bíblicas con derechos de autor que impiden su distribución. Eso hace casi imposible la creación de un software como e-Sword.

  Las cuatro versiones incluidas en la aplicación son de dominio público o se distribuyen bajo licencias que permiten su uso gratuito sin necesidad de permisos de una editorial. Esto mantiene la aplicación completamente gratuita.

- **¿Por qué no incluye la aplicación una función de lectura en voz alta?**
  La lectura en voz alta depende por completo del motor de voz (TTS) que cada dispositivo trae instalado, no de un reproductor propio de la aplicación. Esa dependencia externa hace que la función falle en la gran mayoría de los casos:

  En Android, el motor tiene un límite de caracteres por llamada que un capítulo completo supera y devuelve un error silencioso; algunos fabricantes (como Samsung) usan motores de voz propios con pausas interminables. En otros dispositivos el motor no está instalado o no arranca.

  En Android 4.4.4 (API 19) el plugin falla directamente al inicializarse porque usa métodos que solo existen desde API 21. En Linux el plugin no tiene soporte, por lo que la función no está disponible en absoluto.

  Ninguno de estos problemas se resuelve desde el código de la aplicación, porque están en la capa del sistema operativo y del fabricante. La función fallaba aproximadamente el 90 % de las veces en Android, así que se decidió retirarla: una función que no funciona genera más frustración que su ausencia.

- **¿Por qué el tamaño de la aplicación es un poco mayor de lo esperado?**
  Porque fue creada en Flutter y contiene un código capaz de adaptarse a cualquier pantalla o sistema en lugar de optimizarse para un solo sistema operativo. Además de esto, contiene funciones como la búsqueda en tiempo real y el uso de gestos que añaden un peso extra.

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