# SEBRP Mines

> **AI usage:** All code in this project was written by hand. The only AI-assisted change is the commit that added this README (cleanup and documentation, done with Claude).

A Garry's Mod addon with defusable SLAM mines (satchels and laser tripmines) where defusing means winning a game of Minesweeper in a UI. Every placed mine gets its own generated field, and a failed defusal sets the mine off. Players can use it as a minigame or as a bomb-defusal activity at events. It includes a training mine placer for practice and an admin weapon with a larger mine stock. All actions are exposed as hooks, and there is an optional GmodAdminSuite logging module.

![Defusing a tripmine by playing Minesweeper](docs/minesweeper-defuse.png)

## Install

Put the folder into `garrysmod/addons/` together with its requirement below. Mines are found under the spawn menu category `SEB:RP - Mines`.

## Requires

- [sebrp_scalableframe](https://github.com/SEBRP/sebrp_scalableframe) for the zoomable Minesweeper UI.
- Optional: [GmodAdminSuite](https://gmodadminsuite.com/) for the logging module in `lua/gmodadminsuite/` (log texts are in German).

## Credits

The SLAM weapon and entity base is derived from the TTT SLAM addon by Zaratusa.

## License

[MITNC-1.0](LICENSE) (MIT with an exclusion for Anthropic and its affiliates, source-available).

## Original notes

The notes from the original readme, kept as they were.

### Later

- mode so no laser appears, they explode on damage or when a linked on explodes
- mode to link all placed satchels, so if one explodes all other explode too

### Description

- can be used as a mini game to have fun while nothing needs to be done
- can be used as mini game to defuse bombs at events

### Dev

- Needs the skilltree / zoomframe ui element

Api:

- Various hooks for server and clientside to hook into

- Serverside
  - "Minesweeper:OpenGame": ply, fieldinfo
  - "Minesweeper:Click": ply, gameid, x, y, fieldinfo
  - "Minesweeper:Win": ply, gameid, fieldinfo
  - "Minesweeper:Lost":  ply , gameid, fieldinfo (table with all informations)
  - "Minesweeper:ClosedUI": ply, gameid // only called if player closes an running game
- Clientside
  - "Minesweeper:OpenGame": {width, height, mines, gameid}
  - "Minesweeper:Click": gameid, {x, y, value} // value is number from 0 to 8
  - "Minesweeper:Lost": gameid, {mines, width, height}, duration // how long was the game played
  - "Minesweeper:CloseGame": gameid, bomb_x, bomb_y
  - "Minesweeper:ClosedUI": gameid
  - "Minesweeper:Win": gameid, {mines, width, height}, duration

The mine hooks are `SEBRP.MinePlaced`, `SEBRP.MineTriggered`, `SEBRP.MineExploded`, `SEBRP.DefusionStart`, `SEBRP.MineDefused`, `SEBRP.MineDefusionFail`, `SEBRP.GeneratedGame`, `SEBRP.TripmineToggled` and `SEBRP.TripmineTriggered`.
