# Third-Party Content Notices

This project incorporates the following third-party biblical texts.
The PolyForm Noncommercial License 1.0.0 that applies to this project's
source code does **not** cover these texts. Each text retains its own
license and copyright, as detailed below.

---

## Reina Valera Gómez (RVG)

- **Copyright:** © 2004, 2010, 2023 Dr. Humberto Gómez Caballero (Iglesia Bautista Libertad de Matamoros, Tam. México).
- **Permission:** The author has granted **explicit permission** to use and distribute this text freely in this application (see the author's email at `docs/RVG_permiso_email.txt`). The author's copyright notice (see `docs/RVG_derechos.pdf`) also states that any church or organization may print or reproduce the text for free distribution, provided no words are changed.
- **License (reference):** Creative Commons Attribution-NonCommercial-NoDerivatives 4.0 International (CC BY-NC-ND 4.0) — https://creativecommons.org/licenses/by-nc-nd/4.0/
- **Source:** JSON file `RVG23-RLI-20261230.json` provided directly by the author (the filename includes the date of the text revision).
- **Modifications:** The JSON was reformatted from the author's flat array to the nested structure used by this application. **No words of the biblical text were changed.** The text retains the author's original formatting markers:
  - `[palabra]` → words added by the translator (rendered in italic in the app)
  - `<palabra>` → words of Christ (rendered in red in the app)
  - `«palabra»` → titles of Psalms and some NT titles (rendered in bold italic; extracted as a centered heading when at the start of a verse)
- **Note on derived versions:** The author's copyright notice requires that no words be changed. This application only changes the *format* (from flat JSON array to nested JSON, and from markers to visual styling). The underlying text is identical to the author's file.

## Jubilee Bible 2000 (JUB)

- **Copyright:** © 2000-2021 Ransom Press International
- **License:** Free for non-profit, non-commercial Bible distribution, provided the content is not altered.
- **Source:** Available from Ransom Press International and eBible.org; distributed in JSON form via the `scrollmapper/bible_databases` repository.
- **Modifications:** Converted from its original format to JSON for use in this application. The biblical text was not altered.

## Updated King James Version (UKJV)

- **Status:** Public Domain
- **Attribution (requested by the author, not legally required):** `"I love Jesus (UKJV)."`
- **Modifications:** Converted from its original format to JSON for use in this application.

## 新標點和合本神版 (Chinese Union Version, Shen Edition, Traditional)

- **Status:** Public Domain (as distributed by the source repository)
- **Source:** `bible-io-json-main` (file `zho-cuv-trad-shen.json`)
- **Note:** The original Chinese Union Version (1919) is in the public domain. This file corresponds to the Shen Edition (神版), which uses the term "神" for "God" instead of "上帝". Some later revisions of the CUV (e.g., the 1988 "New Punctuation" edition) may be subject to copyright in certain jurisdictions; redistributors of this file are advised to verify the specific edition they redistribute.

---

## Scope of the Project's Own License

The PolyForm Noncommercial License 1.0.0 that governs this project's
source code (see `LICENSE.md`) does not extend to any of the third-party
biblical texts listed above. Each text is governed exclusively by its
own license and copyright as described in this document.
