# Bible Devotional MG

**English** | [Español](./README.es.md)

This is a project to read and reflect on the Word of God.

## Features

- Integration with four public-domain or freely-licensed Bible versions:
  - **Reina Valera Gómez (RVG)** — Spanish, CC BY-NC-ND 4.0
  - **Jubilee Bible 2000 (JUB)** — English, free non-commercial use
  - **Updated King James Version (UKJV)** — English, public domain
  - **新標點和合本神版 (CUV, Shen Edition, Traditional)** — Chinese, public domain
- One hundred percent free, with no ads or premium features.
- Available for Android and Linux.
- Minimalist but not simple.
- Real-time search.
- Ability to bookmark verses.
- Ability to adapt to any screen size or orientation.
- Light and dark modes.
- Distraction-free mode.

## Screenshots
![Themes: Light/Dark](screenshots/captura1.png)
![Easy navigation](screenshots/captura2.png)
![Real-time search](screenshots/captura3.png)
![Pinned verses](screenshots/captura4.png)

## Roadmap

- **Version 1.9.0:** Only the Reina Valera Gómez (RVG) text, with a Spanish interface.
- **Version 2.0.0:** Add Jubilee Bible 2000 (JUB) and Updated King James Version (UKJV), plus an English interface option.
- **Version 2.2.0:** Add 新標點和合本神版 (Chinese Union Version, Shen Edition, Traditional), plus a Chinese interface option.

## Installation

- **Android**: download the APK from [GitHub Releases](https://github.com/MaikelGlez/biblia_devocional_mg/releases/latest).
  - `BibliaDevocionalMG-<version>-universal.apk` works on any Android device.
  - `BibliaDevocionalMG-<version>-arm64-v8a.apk` is smaller and only for modern 64-bit phones.
- **Linux**: download the tar.gz from the same [Releases](https://github.com/MaikelGlez/biblia_devocional_mg/releases/latest) page.

## Frequently Asked Questions

- **What is the name of the application?**
  The application is called "Biblia devocional MG". It is only called "Biblia MG" when a short name is required. The letters "MG" do not refer to the name of any Bible version included in the project, but to the initials of the name of the application's creator (MG = Maikel González).

- **Why these Bible versions and not others?**
  Our idea is to create a devotional Bible reading application that reaches the greatest possible number of people, without turning it into an endless list of Bibles and languages. That is why we include Bibles in Spanish (because it is the author's language), English (because it is the most widely distributed language and the second language of many people), and Chinese (because it is the most spoken language, even though its use is mainly concentrated in China).

  The Bibles used in this application have required intense work, because publishers protect their Bible versions with copyright that prevents their distribution. That makes it almost impossible to create software like e-Sword.

  The four versions included in the application are in the public domain or are distributed under licenses that allow free use without the need for permission from a publisher. This keeps the application completely free.

- **Why doesn't the application include a text-to-speech (read aloud) feature?**
  Text-to-speech depends entirely on the TTS engine that each device ships with, not on a player owned by the application. That external dependency makes the feature fail in the vast majority of cases:

  On Android, the engine has a character limit per call that a full chapter exceeds, and it returns a silent error; some manufacturers (such as Samsung) use their own TTS engines with endless pauses. On other devices the engine is not installed or does not start.

  On Android 4.4.4 (API 19) the plugin fails directly on initialization because it uses methods that only exist since API 21. On Linux the plugin has no support, so the feature is not available at all.

  None of these problems can be solved from the application's code, because they live in the operating system and manufacturer layer. The feature failed about 90% of the time on Android, so it was decided to remove it: a feature that does not work is more frustrating than its absence.

- **Why not add daily promises and Bible games?**
  Because we want the application to be as simple as possible and free of distractions, to encourage an encounter with God.

- **Did you use AI to develop the project?**
  Yes, extensively. My background in Flutter is limited, and AI has been key to building, testing, and documenting the application, always under my direction and review.

## License

This project is distributed under the **PolyForm Noncommercial License 1.0.0**, with an additional notification requirement.

- You may use, study and modify the code for non-commercial purposes.
- You may **not sell** the code or use it for commercial purposes.
- The third-party Bible texts included in this application are governed by their own licenses. See [NOTICE.md](./NOTICE.md) for the complete notices and attributions.

This is only a summary. The binding legal terms are in the [LICENSE.md](./LICENSE.md) file.

## Contact

- Author: Maikel González Guadarrama ([@MaikelGlez](https://github.com/MaikelGlez))
- Email: maikel.glez.guad@gmail.com
- Repository: https://github.com/MaikelGlez/biblia_devocional_mg