# AddonCheckup

An addon for **World of Warcraft: Forever** and **Retail** that tells which addons freeze the game when you log in, and
how much each one weighs.

It loads before the other addons and measures them while the game starts. If the game was frozen for more than a second,
a window opens by itself, never in combat, and says:

- How long the game was frozen, and how much of it was the worst addon, the others and the game itself.
- For each addon, how long it froze the game, how long it took to load, and its memory.
- A score from 0 to 100, by how long it usually freezes the game, and the color of its last logins, to tell what always
  happens from what happened once.

The list can be searched by addon or creator, and filtered by score and by creator. It can also join the parts of an
addon, or everything of a creator, in one line. A click on the title of a column orders by it, and another one turns the
order around. Under it, a sentence tells how much memory the addons that are seen use together and how much longer they
make the login. All of it can be copied as a text.

The first time that an addon is to blame, it asks whether to skip it in the check. A skipped addon is not a reason to
warn, and it can be undone in the list. A `/reload` never opens the window by itself.

`/checkup` or `/addoncheckup` opens and closes the window at any moment, and `/checkup demo` shows an example with
addons that do not exist. The button "Addon list" opens the one of the game, where an addon is turned off. It speaks
English, Spanish, French, German, Portuguese and Italian.

While you play it goes on measuring, place by place: the frame rate, the freezes, the latency and what each addon takes,
with the combats and each boss apart. In a dungeon or a raid it also counts the memory, when you enter and when you
leave. It takes about a thousandth of the time of a frame, as the game does most of the work. The last ten places are
saved, without the ones of less than a minute and never in more than 42 KB.

To count the memory stops the game, some two tenths of a second with a hundred addons. So it is only done behind a
loading screen: the one of the login and the ones of a dungeon or a raid, which take that much longer. The window never
counts it.

You can turn that off with "Measure always while I play". Then nothing is left running, and it only measures between a
click on "Analyze" and another one on "Stop and see".

The tab "Playing" of the window has the place where you are now, brought up to date every second, and the last ones:
when and where it was, how long, the frame rate, the freezes and the addon to blame for most of them. There you delete
one of them or all.

A click on a place tells what happened in it: who had a part in the freezes and which ones are of the game itself, what
the addons take of each frame, the memory that grew and the network. A line of time shows the frame rate with every
freeze and every boss: a click on a freeze tells who took each part of it, and on a boss, only its fight. You can look
at the whole place, only at its combats, out of them, or at each boss, and see it addon by addon. All of it can be
copied as a text.

## Install

From CurseForge, where it is called AddonCheckup, or with the zip of the
[last version](https://github.com/enylrad/AddonCheckup/releases/latest), unpacked in the `Interface\AddOns` folder of the
game.

From a clone, link it into both games:

```powershell
./tools/link-wow.ps1 -WowRoot "D:\Games\World of Warcraft"
```

The folder in the game is `!!!AddonCheckup`, and it has to be: the game loads the addons in the order of the names of
their folders, and only who loads first can measure the others.

## Development

How to take part is in [CONTRIBUTING.md](CONTRIBUTING.md).

Once after cloning, install the tools and turn on the git hooks (needs Node.js, the version in `.nvmrc`):

```powershell
./tools/setup.ps1
```

`npm run check` runs every check. How a change is made is in [docs/WORKFLOW.md](docs/WORKFLOW.md), and what the game
answers is in [docs/KNOWLEDGE.md](docs/KNOWLEDGE.md). How a version is published is in
[docs/RELEASING.md](docs/RELEASING.md).

## License

GNU Lesser General Public License v3.0 (LGPL-3.0). See [LICENSE](LICENSE) for the LGPL terms and [COPYING](COPYING) for
the GNU GPL v3 they build on.

World of Warcraft belongs to Blizzard Entertainment. This addon is not made or endorsed by Blizzard.
