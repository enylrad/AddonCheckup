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
| The addons load after the ones of Blizzard, in alphabetical order of their folders, and each one after the ones it depends on | `Told` | [Wiki](https://warcraft.wiki.gg/wiki/AddOn_loading_process) | |
| **`!!!` loads before every other addon of the player** | `Once` | The probe on 2026-12-31, one login in each game, with 58 and 103 addons: none had loaded before | |
| Some addons of Blizzard load last, such as `Blizzard_TimeManager`, once the server answers. Between the last addon and them went 7 and 18 seconds, which are not a load | `Once` | The same | |
| `LOADING_SCREEN_DISABLED` comes after `PLAYER_ENTERING_WORLD` and before the first `OnUpdate`, 1.3 and 2.1 seconds later | `Once` | The same | A `/reload` |
| `LoadFirst` in the TOC is only for the addons of Blizzard | `Told` | [Wiki](https://warcraft.wiki.gg/wiki/TOC_format), among the restricted ones | |
| `ADDON_LOADED` comes when all the files and the saved variables of an addon are loaded, then `PLAYER_LOGIN`, then `PLAYER_ENTERING_WORLD` | `Told` | The same wiki | When the loading screen goes away |
| `PLAYER_LOGOUT` is the last event before the saved variables are written, on a logout and on a `/reload`. After a crash nothing is saved | `Once` | [Wiki](https://warcraft.wiki.gg/wiki/Saving_variables_between_game_sessions), and in Retail on 2026-12-31 the place where the game was closed was saved | Forever, and a crash |

## What the game measures

| Fact | Proof | How it was tried | Not covered |
| --- | --- | --- | --- |
| The game measures each addon by itself, with `C_AddOnProfiler`: the last frame, the worst one, the average, and how many went over 1, 5, 10, 50 ms and more. No option has to be turned on | `Read` | `Blizzard_APIDocumentationGenerated`, the same in both games | |
| **In an `OnUpdate`, `LastTime` is the frame before, for an addon and for the application.** The events of the new frame have already been answered, so a clock looked at there goes one frame ahead | `Solid` | The probe in both games: 120 milliseconds wasted in an `OnUpdate` were in `LastTime` in the next one, and a freeze of 12 seconds was in the one after the clock had seen it | |
| The first frame has all that the addons did in `ADDON_LOADED`, `PLAYER_LOGIN` and `PLAYER_ENTERING_WORLD`. For it, the time of the application is wrong: 1 and 92 milliseconds, against 849 and 949 of the addons | `Once` | The same: the 40 milliseconds wasted in `PLAYER_LOGIN` were there | |
| It does not count the load of the files | `Once` | The same: the 20 milliseconds wasted there were nowhere | |
| All the answers to `ADDON_LOADED` together were 7 and 123 milliseconds | `Guess` | What `SessionAverageTime` of all the addons said in `PLAYER_LOGIN`, supposing that it is a sum before the first frame | |
| It also gives the same numbers for all the addons together and for the whole application | `Read` | The same | |
| The time of the application is the one from a frame to the next, so the wait of the limit of frames counts | `Once` | The probe: it was the `elapsed` of `OnUpdate`, also in quiet frames | A very low limit |
| The time goes to the addon that created the frame or the timer, whoever wrote the code that runs. So a library that several share is blamed on one of them | `Told` | [Wiki](https://warcraft.wiki.gg/wiki/API:C_AddOnProfiler.GetAddOnMetric) | |
| The numbers are read also in combat, against a boss and in a raid: the restrictions on addons do not hide them, nor the frame rate, `GetNetStats` or `GetInstanceInfo` | `Solid` | A probe on 2026-12-31: in both games with each restriction forced, where 20 milliseconds wasted were told as 20.0, and in Retail against one real boss | A real boss in Forever |
| **`SessionAverageTime` is of more frames for an addon than for all of them together.** For all of them, with `GetOverallMetric`, it is of the `OnUpdate` that went by. For an addon it is of some 780 more, so what it took at the login weighs for minutes: the costs came out up to twice too high | `Solid` | A probe in Retail on 2026-12-31, with 104 addons, against the sum of `LastTime` in every frame: 766 to 786 at nine moments after a login, and 793 to 797 after two `/reload` | Why, how many in another login, and Forever |
| So what an addon took between two moments comes from its average by the frames that make all the addons add up to the average of all of them, with the ones before the `/reload` | `Once` | Addon by addon against the sum of `LastTime` in every frame, in Retail on 2026-12-31 after a `/reload`: five stretches of 450 to 1950 frames were 0.4 % away at most, and all of them together 0.08 % | A login without a `/reload`, a combat, and Forever |
| The averages already have the work of the first frame after a login or a `/reload` when its `OnUpdate` comes, and `LastTime` tells it again in the next one: 2.2 to 3.1 seconds in Retail. So neither is compared with the other from there. After any other loading screen it was 8 to 19 milliseconds | `Solid` | The same probe: four `/reload` and three loading screens | Forever |
| The averages can still be read in `PLAYER_LOGOUT` | `Once` | The same probe: they were the ones of `PLAYER_LEAVING_WORLD`, for 87 addons | Forever |
| Looking at every addon once a second is no good for an average: it was 15, 24 and 39 % away | `Solid` | The same, three times in Forever | |
| To add up in each frame and ask only for all the addons together takes 0.005 to 0.009 milliseconds of a frame, about 0.1 %. To ask for each addon in every frame takes 0.034 to 0.054 | `Solid` | The same in both games, with 65 and 106 addons loaded, in quiet and in combat | |
| To ask once for each of 106 addons takes 0.04 to 0.05 milliseconds | `Once` | The same, in Retail | |
| **The averages do not start again on `/reload`**, as the source says ("since application startup") and against the [wiki](https://warcraft.wiki.gg/wiki/API:C_AddOnProfiler.GetOverallMetric). They go on with the frames of before | `Solid` | The same probe: 11597 frames before one `/reload` and 21602 before the next one, and the averages were of 11597 and 21602 more than the ones that went by since, in some thirty stretches | Going back to the list of characters, and Forever |
| How many frames an average has comes from how it changes: with `A0` and `A1` the average of all the addons at two moments, and `S` the milliseconds that they took in the `m` frames between them, it had `(A1 * m - S) / (A0 - A1)` frames | `Solid` | Those same numbers: 0.6 % away at most. The first frame after a `/reload` has to be left out | |
| The memory is only known after `UpdateAddOnMemoryUsage`, which counts every addon and stops the game while it does: 97 to 119 milliseconds with 65 addons loaded, and 167 to 226 with 106 | `Solid` | A probe on 2026-12-31, eight times in Forever and four in Retail | |
| Counted in `PLAYER_ENTERING_WORLD` it is behind the loading screen, which was 1.2 to 2.1 seconds from going away, some 0.2 more than without it | `Solid` | The same, in four of eight loading screens of Retail | Forever |
| To open the window of AddonCheckup, with the memory counted then, stopped the game 242 to 268 milliseconds in Retail with 104 addons, and 112 in Forever. So it is counted at the login, behind the loading screen, and never when the window opens | `Solid` | What AddonCheckup itself saved of three logins in Retail and one in Forever, on 2026-12-31 | What is left of it without the memory |
| `EncounterAverageTime`, read in `ENCOUNTER_END`, is the average of each addon in that boss | `Once` | The same, against one boss in Retail: 7 % away from what `SessionAverageTime` gives for it | Forever, and read after a loading screen |
| The name of the boss is read in `ENCOUNTER_START` and `ENCOUNTER_END`, with the restrictions on addons on | `Once` | The same boss | Forever |

## What an addon says of itself

| Fact | Proof | How it was tried | Not covered |
| --- | --- | --- | --- |
| `C_AddOns.GetAddOnMetadata(name, "Group")` is the family of an addon. The game sets it by itself for the ones with similar names and dependencies, and it is their own name for the others | `Read` | The comment in `AddonList_Update` of `Blizzard_AddOnList`, the same in both games | How it decides that two names are similar |
| `Author` can be missing, name several people, and have the codes that paint a text | `Solid` | The TOC of the 130 addons of a Retail and the 69 of a Forever, on 2026-12-31: 27 and 18 have none, 12 and 6 name several, and the longest has 99 letters | |

## The interface

| Fact | Proof | How it was tried | Not covered |
| --- | --- | --- | --- |
| Both games have the same pieces for a window: `DefaultPanelTemplate`, `InsetFrameTemplate`, `UIPanelButtonTemplate`, `UICheckButtonTemplate`, `UIPanelCloseButtonNoScripts` and `MinimalScrollBar` | `Read` | `Blizzard_SharedXML` | How they look |
| `SearchBoxTemplate` writes its own instructions with `self.Instructions` and needs its script `OnTextChanged`, so another one is added with `HookScript` | `Read` | `InputBoxTemplates.lua`, the same in both games | |
| `WowStyle1FilterDropdownTemplate` is a `DropdownButton`: it fills its menu as soon as it gets it with `SetupMenu`, and again each time that it opens. It keeps it open while its boxes are clicked, and shows a cross to clear them, with `SetIsDefaultCallback` and `SetDefaultCallback` | `Read` | `DropdownButton.lua` and `MenuTemplates.lua` of `Blizzard_Menu`, the same in both games | How a menu of fifty creators scrolls |
| `InputScrollFrameTemplate` is a box of several lines that scrolls. It takes its width when it is created, so the one of its `EditBox` is set again once it has its place | `Read` | `InputBoxTemplates.lua`, the same in both games | |
| `PanelTabButtonTemplate` is a tab that hangs under a window. Each one goes by itself into `Tabs` of its window, `PanelTemplates_SetNumTabs` places all but the first, and `PanelTemplates_SetTab` lights one up | `Read` | `SharedUIPanelTemplates.xml` and `.lua`, the same in both games | How they look |
| The list of addons of the game opens with `ShowUIPanel(AddonList)`, as the menu of the game does | `Read` | `GameMenuFrame.lua` and `AddonList.lua`, the same in both games | Opened by an addon |
| `CreateLine` draws a line between two points, with `SetStartPoint`, `SetEndPoint` and `SetThickness` | `Once` | Used by `Blizzard_SharedXML` in both games, and seen in Retail on 2026-12-31 | Forever |
| The arrow of a column, the atlas `auctionhouse-ui-sortarrow`, is turned upside down with `SetTexCoord(0, 1, 1, 0)`: in an atlas they are parts of its own picture | `Read` | `Blizzard_AuctionHouseTableBuilder.lua`, the same in both games | How it looks |
| A button with `LockHighlight` has the font of its highlight, which in `UIPanelButtonTemplate` is white, and not the one of `SetNormalFontObject` | `Once` | Seen in Retail on 2026-12-31, and `SharedUIPanelTemplates.xml`, the same in both games | Forever |
| `SecondsToClock` and `FormatShortDate` write a length and a day as the language of the client does | `Read` | `TimeUtil.lua`, the same in both games | |
| `WowScrollBoxList` can have lines of several heights, with `SetElementExtentCalculator` and `SetElementFactory`. It only makes the lines that are seen, and uses them again | `Read` | `ScrollBoxListView.lua` and `ScrollBoxLinearView.lua`, the same in both games | |
| The list of addons draws the `IconTexture` of the TOC at 20 points, and a question mark when there is none | `Read` | `AddonList.lua` of `Blizzard_AddOnList`, the same in both games | |
| It reads the icon from the folder of the addon, also when that one begins with `!!!`: a `TGA` of 32 pixels and 32 bits, without compression, named without its extension | `Once` | `!!!AddonCheckup\Media\Icon`, seen by the owner in the list of addons of Retail on 2026-12-31, after opening the game again | Forever |
