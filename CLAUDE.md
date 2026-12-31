# AddonCheckup

AddonCheckup is an addon for World of Warcraft: Forever and Retail. It tells the player which addons freeze the game
when they log in, how long each one takes to load and how much memory it takes. It also measures them while the player
plays. It must weigh almost nothing itself: an addon that slows the game down has no right to blame others for it.

This file is about AddonCheckup. The rules that hold in any repository of the owner (working together, code, git) are in
`.claude/rules/general/`. Claude Code loads both; with another assistant, read them.

## Where things are

Read what the task needs, not everything.

| To | Read |
| --- | --- |
| Write Lua, or know what the addon never does | [.claude/rules/lua.md](.claude/rules/lua.md) |
| Write or translate a text | [.claude/rules/texts.md](.claude/rules/texts.md) |
| Write a test, or know what is checked where | [.claude/rules/tests.md](.claude/rules/tests.md) |
| Know what loads, and in which order | [!!!AddonCheckup.toc](!!!AddonCheckup.toc) |
| Follow the process, run the checks, try a change in the game | [docs/WORKFLOW.md](docs/WORKFLOW.md) |
| Publish a version | [docs/RELEASING.md](docs/RELEASING.md) |
| Know what the game answered already, before asking the owner to try it | [docs/KNOWLEDGE.md](docs/KNOWLEDGE.md) |

## What is particular here

- Branches start from `develop`: `feature/<name>`, `fix/<topic>`, `docs/<topic>`, `build/<topic>` or `test/<topic>`.
  `master` holds released versions only. Pull requests into `develop` are squashed.
- The repository is public: the CI runs on every pull request, and the rulesets of `.github/rulesets/` let nothing reach
  `develop` or `master` without it.
- **The game runs nowhere but in the game.** The tests run the addon against a made-up API. After `npm run check` the
  owner tries the change, and the game loads the checked-out branch through the link of `tools/link-wow.ps1`. Say what
  to try. Never say a change was verified in the game.
- **What no document says for sure is asked to the game first**, with the probe of `Dev/`, and noted in
  `docs/KNOWLEDGE.md`.
- **Nothing of another addon enters the repository**, neither code nor data, and nobody is told off in public: the tests,
  the screenshots and the pull requests name addons that do not exist.
- The product speaks English, Spanish (the one of Spain), French, German, Portuguese (the one of Brazil) and Italian.
- `gh` acts as the account of the owner, in the same call: `GH_TOKEN=$(gh auth token -u enylrad) gh …` in Git Bash, or
  `$env:GH_TOKEN = gh auth token -u enylrad; gh …` in PowerShell.
