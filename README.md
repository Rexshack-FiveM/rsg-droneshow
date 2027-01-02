# rsg-droneshow

> **For FiveM for GTA V Enhanced only.** Not yet tested in game.

Drone light shows over the city that every player sees at the same time.

## Use
Staff (`rsg.admin` or `rsg.mod`) type `/droneshow`, pick a display, location and colour, then press **Start show**. **Stop show** ends it for everyone.

Displays: Classic show, New Year countdown, Hearts, Shapes, or your own message (`|` starts a new line; letters A-Z, numbers and `! ? . - ' &`).

Shows only run when it is dark: 21:00 to 05:00 on the game clock (`Config.Night`). By day the **Start show** button is off, and a show still running at 05:00 ends.

## Install
1. Requires rsg-core, and rsg-weather for the game clock. Put the folder in your resources and add `ensure rsg-droneshow` to server.cfg after rsg-core.
2. No database tables and no items.
3. Check the four locations in game and adjust `coords`, `height` and `heading` in `shared/config.lua`.

Language: `setr rsg_locale "en"` (en, de, el, es, fr, ja, nl, pl, pt-br, ro). See DOCS.md for details.

## Discord log
Channel `droneshow`: `set rsg_webhook_droneshow "https://discord.com/api/webhooks/..."`. Logs show starts and stops (`Config.LogStart`, `Config.LogStop`).

## 1.1.1: fixes
- The drone model is loaded once, not asked for again in every frame, and leaves memory when the show ends or the player is far away.
- The control panel does not open while the player is down, in the pause menu or using another page, and closes when the player goes down.

## 1.1.2: fixes
- An unused style is gone. Nothing works differently.

## Support
- https://buymeacoffee.com/rexshack
- https://rexshack.tebex.store

## License
Copyright (C) 2026 RexShack. Released under the [GNU General Public License v3.0](LICENSE) (GPLv3).
