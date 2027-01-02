# rsg-droneshow documentation

## How it works
The server holds which show is running and when it started. Each client works out the drone positions itself and draws them as lights, so nothing is networked per drone. Players who join later see the show at the correct point. Players further than `Config.RenderDistance` draw nothing.

## Settings (`shared/config.lua`)
| Setting | Meaning |
|---|---|
| `Drones` | Number of drones. Lower it if frame rate drops |
| `LightSize`, `Scale` | Size of each light and of the formations |
| `Transition`, `Liftoff` | Seconds between formations, and to take off or land |
| `Props` | Drone models shown to players close by |
| `Locations` | Ground position, picture height and viewing heading |
| `Colours`, `Shows` | Colours and displays |
| `Blip`, `Announce` | Map blip and start message |
| `Night` | Hours when shows are allowed: `From` (21) to `To` (5). `Enabled = false` allows them all day |
| `MaxTextLength`, `StartCooldown` | Limits |

## Only when dark (1.1.0)
The server reads the hour from rsg-weather (`GetTime`) before every start, from the panel and from `StartShow`, and refuses outside `Config.Night`. While a show runs it checks every 2 seconds and ends the show for everyone once it is light, also when an admin changes the time. If rsg-weather is not running there is no shared clock, so shows are allowed at any time. Dark weather by day does not count.

## Adding a display
Add an entry to `Config.Shows` with `id`, `label` and `steps`. Shapes: ring, sphere, heart, star, spiral, helix, torus, cube, wave, text. `spin` is degrees per second. Long words are drawn smaller; more than about 10 letters thins the dots, so split text with `|` or raise `Drones`.

## Server exports
```lua
exports['rsg-droneshow']:StartShow('newyear', 'legion')            -- returns true or false (false by day)
exports['rsg-droneshow']:StartShow('custom', 'pier', 'gold', 'HELLO')
exports['rsg-droneshow']:StopShow()
```

## Security
Opening, starting and stopping are checked against the ACE permissions on the server. Show, location, colour and text are validated there.

## Discord log
Channel `droneshow`, events `start` and `stop` (also when a show ends because it is light).

## Check in game
Location coordinates and headings (text must read the right way round), the drone prop model, and frame rate with your drone count.

## 1.1.1: fixes
- The drone model is loaded once, not asked for again in every frame, and leaves memory when the show ends or the player is far away.
- The control panel does not open while the player is down, in the pause menu or using another page, and closes when the player goes down.

## 1.1.2: fixes
- An unused style is gone. Nothing works differently.
