---
paths:
  - "Locales/**"
  - "*.toc"
---

# Texts

- **Every text a player sees** is a key in `Locales/enUS.lua` and in `Locales/esES.lua`, with the same key in the same
  place. What only a developer sees, in `Dev/`, is in English and is not translated.
- **Keys** are in upper case with the area first (`WINDOW_`, `SKIP_`).
- **The same values in every language**: a text that takes `%d` in English takes `%d` in Spanish.
- **Spanish is the one of Spain, with the words of the official client.** esMX uses the same texts.
- **Comments and keys are in English**, also in the files of the other language.
- **A text never claims more than what is known.** What was not measured is "no data", and what the game blames on an
  addon can be the work of a library that it shares with others: the text says so.
