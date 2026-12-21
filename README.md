# Bible Devotional MG

**English** | [Español](./README.es.md)

This is a project to read and reflect on the Word of God. It offers a digital Bible to those who do not have a physical one or prefer to read it in digital format.

## Features

- Integration with four public-domain or freely-licensed Bible versions:
  - **Reina Valera Gómez (RVG)** — Spanish, CC BY-NC-ND 4.0
  - **Jubilee Bible 2000 (JUB)** — English, free non-commercial use
  - **Updated King James Version (UKJV)** — English, public domain
  - **新標點和合本神版 (CUV, Shen Edition, Traditional)** — Chinese, public domain
- One hundred percent free, with no ads or premium features.
- Available for Android, Linux and Windows.
- Minimalist but not simple.
- Real-time search.
- Ability to bookmark verses.
- Ability to adapt to any screen size or orientation.
- Light and dark modes.
- Touch response for zoom, distraction-free mode and chapter switching.

## Roadmap

- **Version 1.0.0:** Only the Reina Valera Gómez (RVG) text, with a Spanish interface.
- **Version 2.0:** Add Jubilee Bible 2000 (JUB) and Updated King James Version (UKJV), plus an English interface option.
- **Version 3.0:** Add 新標點和合本神版 (Chinese Union Version, Shen Edition, Traditional), plus a Chinese interface option.

## Installation

- **Android**: download from the Play Store.
- **Windows**: download from https://github.com/MaikelGlez/biblia_devocional_mg
- **Linux**: available at https://github.com/MaikelGlez/biblia_devocional_mg

## Frequently Asked Questions

- **Why isn't it available for iOS or Mac?**
  Because it requires having a Mac and an iPhone, and I don't have them. Also, you need to pay for a developer account, which I cannot do from my country (Cuba). If in the future I could overcome these barriers, I would gladly create a version for those systems.

- **Why these Bible versions and not others?**
  Our idea is to create a devotional Bible reading application that reaches the greatest possible number of people, without turning it into an endless list of Bibles and languages. That is why we include Bibles in Spanish (because it is the author's language), English (because it is the most widely distributed language and the second language of many people), and Chinese (because it is the most spoken language, even though its use is mainly concentrated in China).

  The Bibles used in this application have required intense work, because publishers protect their Bible versions with copyright that prevents their distribution. That makes it almost impossible to create software like e-Sword.

  The four versions included in the application are in the public domain or are distributed under licenses that allow free use without the need for permission from a publisher. This keeps the application completely free.

- **Why doesn't the application include a text-to-speech (read aloud) feature?**
  Text-to-speech depends entirely on the TTS engine that each device ships with, not on a player owned by the application. That external dependency makes the feature fail in the vast majority of cases:

  On Android, the engine has a character limit per call that a full chapter exceeds, and it returns a silent error; some manufacturers (such as Samsung) use their own TTS engines with endless pauses. On other devices the engine is not installed or does not start.

  On Android 4.4.4 (API 19) the plugin fails directly on initialization because it uses methods that only exist since API 21. On Linux the plugin has no support, so the feature is not available at all.

  None of these problems can be solved from the application's code, because they live in the operating system and manufacturer layer. The feature failed about 90% of the time on Android, so it was decided to remove it: a feature that does not work is more frustrating than its absence.

- **Why is the application size a little larger than expected?**
  Because it was created in Flutter and contains code capable of adapting to any screen or system instead of being optimized for just one operating system. In addition to this, it contains features such as real-time search and the use of gestures that add extra weight.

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