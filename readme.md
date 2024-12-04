# Minesweeper Minigame

- can be used as a mini game to have fun while nothing needs to be done
- can be used as mini game to defuse bombs at events
- create swep which only places tripmines, laser will get activated if you press r / deactivated when pressed again.
  - unlimited ammo for this type so event people can use them properly
  - can be defused by playing minesweeper or anything else
  - mode to link all placed satchels, so if one explodes all other explode too
  - mode so no laser appears, they explode on damage or when a linked on explodes
  - add blinking if they are active but have no laser
  - show laser only if active
- remove satchel mode
Dev:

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
