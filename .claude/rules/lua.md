---
paths:
  - "**/*.lua"
  - "*.toc"
---

# Lua for the game

- **Lua 5.1, as the client runs it.** No `goto`, integer division or bit operators, and no `require`, `os`, `io` or
  `debug`. `time()` and `date()` are globals of the game.
- **One namespace.** Every file starts with `local _, ns = ...` and hangs its module from `ns`. No new global: the ones
  that exist are listed in `.luacheckrc`.
- **A new file goes into `!!!AddonCheckup.toc` in the same commit**, after what it needs.
- **Two games, one code.** Forever and Retail share every API used here. One that is only in one of them is not used.
- **Say how sure you are of an API.** The source is [Gethe/wow-ui-source](https://github.com/Gethe/wow-ui-source),
  branches `forever` and `live`. What only the game can answer is asked with the probe before anything is built on it.
- **`Dev/` is for the developer.** It is listed in the TOC between the marks of `do-not-package`, and nothing out of it
  needs it.
- **`Core/` measures and decides, and `UI/` shows it.** `Core/` creates no visible frame. Logic comes with its test.
- **What is saved outlives the version**: a later version has to read it.
- **Numbers have a name**, at the top of the file, with a comment when the name cannot say why.
- **The game is the proof, and only the owner can give it.** Never say a change works in the game.

## It weighs nothing

- No library, and no event or `OnUpdate` left once the measure of the login is over, except the ones of `Core/Play.lua`,
  which the player can turn off, and then not even those.
- In each frame, `Core/Play.lua` only adds up. It asks for every addon only in a slow frame, and when a place, a combat
  or a boss begins and ends.
- The window is created only when it is going to be seen.
- What stops the game, such as counting the memory, is only done behind a loading screen: the one of the login, and the
  ones of a dungeon or a raid. The window never does it.

## What the addon never does

- It never turns an addon on or off, and changes nothing of another one.
- It never opens a window in combat.
- It never saves the name of a player.
