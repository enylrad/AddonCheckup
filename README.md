# SlowBoot

An addon for **World of Warcraft: Forever** and **Retail** that will tell which addons freeze the game when you log in,
and how much each one weighs.

It loads before the other addons, measures them while the game starts, and then turns itself off. It is in development:
for now it measures, and shows nothing yet.

## Install

There is no published version yet. From a clone, link it into both games:

```powershell
./tools/link-wow.ps1 -WowRoot "D:\Games\World of Warcraft"
```

The folder in the game is `!!!SlowBoot`, and it has to be: the game loads the addons in the order of the names of their
folders, and only who loads first can measure the others.

## Development

How to take part is in [CONTRIBUTING.md](CONTRIBUTING.md).

Once after cloning, install the tools and turn on the git hooks (needs Node.js, the version in `.nvmrc`):

```powershell
./tools/setup.ps1
```

`npm run check` runs every check. How a change is made is in [docs/WORKFLOW.md](docs/WORKFLOW.md), and what the game
answers is in [docs/KNOWLEDGE.md](docs/KNOWLEDGE.md).

## License

GNU Lesser General Public License v3.0 (LGPL-3.0). See [LICENSE](LICENSE) for the LGPL terms and [COPYING](COPYING) for
the GNU GPL v3 they build on.

World of Warcraft belongs to Blizzard Entertainment. This addon is not made or endorsed by Blizzard.
