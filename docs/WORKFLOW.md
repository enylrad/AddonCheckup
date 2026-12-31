# Workflow

What holds in any repository of the owner is in [git.md](../.claude/rules/general/git.md); this is what is particular
here.

## The cycle of a change

1. **Decide.** Something a player will see differently is shown to the owner before it is coded, as a drawing. Something
   that depends on what the game answers waits until the game was asked.
2. **Build**, on a branch from `develop`: the logic with its test, then what is saved, then what the window shows.
3. **Self-check.** `npm run check`, and the whole diff read again.
4. **Try it in the game.** Only the owner can: say what to try. What it teaches is noted in [KNOWLEDGE.md](KNOWLEDGE.md).
5. **Open the pull request**, once no other is open. **The owner approves and merges, always.**

## Checks

| Moment | What is checked |
| --- | --- |
| Claude runs a command | It does not skip the hooks, rewrite pushed history, push to the main branches, approve or merge |
| `git commit` | The branch, the message, and that the staged Lua is formatted and passes the linter |
| `git push` | The branch, that nothing is left uncommitted, and `npm run check` |
| Pull request (`.github/workflows/ci.yml`) | The title and the messages, `npm run check` on a clean machine, and that the addon packages |

`npm run check` runs the linter (luacheck), the formatter (StyLua), the TOC, the texts, the version with its notes, the
tests of the tools and the tests of the addon. `npm run format` formats the code. `./tools/setup.ps1` prepares a clone once.

The rules of `.github/rulesets/` let nothing be merged into `develop` or `master` without the checks of the pull
request. A change in those files changes nothing by itself: the owner applies them in GitHub. The `AddonCheckup`
artifact of a run is the addon as it would be published. How a version is published is in [RELEASING.md](RELEASING.md).

## Trying it in the game

`./tools/link-wow.ps1 -WowRoot "<World of Warcraft folder>"` links the clone into Forever and Retail. The game then
loads **the branch that is checked out**: do not switch branches while trying one.

- A new addon, or a new file in the TOC, needs the game to be restarted. Any other change loads with `/reload`.
- `/console scriptErrors 1` shows the errors of Lua.
- The game writes what is saved on `/reload` and on logout, and not before.

## Taking a screenshot

A screenshot never shows a real addon, which would be told off in public for a slow login. Type `/checkup demo`: its
addons do not exist, only the numbers of AddonCheckup itself are true, and what is answered there is not saved.
`/checkup` goes back to the real ones.
