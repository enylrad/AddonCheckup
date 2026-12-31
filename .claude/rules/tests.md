# Writing tests

**A test is useful if it fails when the behavior breaks.** Coverage only says that the code ran.

Nothing here can run the game. A test loads the Lua of the addon outside it, with the API of the game replaced by the
made-up answers of `tests/game.lua`. When the addon starts using another API, its answer is added there as the client
gives it, read in its source or seen with the probe.

`npm run test:core` runs every `tests/*_test.lua` in Lua 5.1, each test in a new one. A file starts with
`local suite = ...` and gets from it `test`, `equal`, `load` (the addon, before any event) and `game`. An error of the
addon fails the test.

- Test what a player or another module would notice, not how it is done inside.
- Write the expected value by hand. Calculating it with the same code proves nothing.
- Include what is awkward: nothing yet, a value that is missing, events out of order, an addon that loads halfway.
- Replace only what is outside: the API of the game and the clock.
- A fixed fault starts with the test that shows it.
