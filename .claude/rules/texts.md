---
paths:
  - "Locales/**"
  - "CHANGELOG.md"
  - "docs/CURSEFORGE.md"
  - "*.toc"
---

# Texts

- **Every text a player sees** is a key in `Locales/enUS.lua` and in the file of every other language, with the same key
  in the same place. What only a developer sees, in `Dev/`, is in English and is not translated.
- **Keys** are in upper case with the area first (`WINDOW_`, `SKIP_`).
- **The same values in every language**: a text that takes `%d` in English takes `%d` in the others.
- **Spanish is the one of Spain, with the words of the official client.** esMX uses the same texts.
- **French, German, Portuguese and Italian** also use the words of the official client, and talk to the player as it
  does: "vous", "Ihr", "você" and "tu".
- **Comments and keys are in English**, also in the files of the other languages. Only the values are
  translated, and the `Notes-` and `Category-` lines of each language in the TOC.
- **`npm run check:locales`** refuses a text that is missing in a language, one that takes other values, one the code
  asks for and is not defined, and one nobody shows.
- **A text never claims more than what is known.** What was not measured is "no data", and what the game blames on an
  addon can be the work of a library that it shares with others: the text says so.

## Release notes

`CHANGELOG.md` is what CurseForge shows to players as the notes of each version.

- **Written for the player**: what they will notice, and which fault was fixed, told as what they saw. Nothing
  technical: no file, API, refactor, tool or check. Work a player cannot notice is left out.
- **Always in English and in Spanish**: one entry `## [version] - date` and one `## [version] - date (Español)`.
- **No real addon is named**, in the notes or in the description, neither to blame it nor to compare with it.
