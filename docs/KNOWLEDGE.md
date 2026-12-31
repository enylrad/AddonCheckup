# What we know of the game

What the game answered, and how good the proof is, so that nothing is tried twice. **Look here before asking the owner
to try something.** The other addons of the owner have a file like this one.

| Proof | It means |
| --- | --- |
| `Solid` | Seen in the game several times, or in two ways that agree |
| `Once` | Seen in the game one time |
| `Read` | It is in the source of the client, and nobody has seen it work |
| `Told` | A guide or another source says it |
| `Guess` | We suppose it, and it is still to be tuned |

"Source" is [Gethe/wow-ui-source](https://github.com/Gethe/wow-ui-source), branches `forever` and `live`, read on
2026-12-31. The games were Forever 1.60.1.71619 and Retail 12.1.7.71586. No names of players, characters or accounts.

## The order of loading

| Fact | Proof | How it was tried | Not covered |
| --- | --- | --- | --- |
| The addons load after the ones of Blizzard, in alphabetical order of their folders, and each one after the ones it depends on | `Told` | [Wiki](https://warcraft.wiki.gg/wiki/AddOn_loading_process) | Whether `!!!` goes before every other name |
| `LoadFirst` in the TOC is only for the addons of Blizzard | `Told` | [Wiki](https://warcraft.wiki.gg/wiki/TOC_format), among the restricted ones | |
| `ADDON_LOADED` comes when all the files and the saved variables of an addon are loaded, then `PLAYER_LOGIN`, then `PLAYER_ENTERING_WORLD` | `Told` | The same wiki | When the loading screen goes away |

## What the game measures

| Fact | Proof | How it was tried | Not covered |
| --- | --- | --- | --- |
| The game measures each addon by itself, with `C_AddOnProfiler`: the last frame, the worst one, the average, and how many went over 1, 5, 10, 50 ms and more. No option has to be turned on | `Read` | `Blizzard_APIDocumentationGenerated`, the same in both games | What it says while the game starts |
| It also gives the same numbers for all the addons together and for the whole application | `Read` | The same | Whether the wait of the limit of frames counts |
| The time goes to the addon that created the frame or the timer, whoever wrote the code that runs. So a library that several share is blamed on one of them | `Told` | [Wiki](https://warcraft.wiki.gg/wiki/API:C_AddOnProfiler.GetAddOnMetric) | |
| The numbers start again on `/reload` | `Told` | The same wiki. The source says "since application startup" | Which of the two is right |
| The memory is only known after `UpdateAddOnMemoryUsage`, which counts every addon | `Read` | `Blizzard_AddOnList`, noted by OMW? on 2026-12-30 | How long it stops the game |
