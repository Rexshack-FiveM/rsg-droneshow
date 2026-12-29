Config = {}

Config.Command = 'droneshow'       -- opens the control panel
Config.Ace = { 'rsg.admin', 'rsg.mod' }

Config.Drones = 300                -- drones in a show (100-500). More gives sharper text but costs more frame time
Config.RenderDistance = 2500.0     -- players further from the show than this draw nothing
Config.LightSize = 0.9             -- metres
Config.Scale = 1.0                 -- size of every formation
Config.Transition = 6.0            -- seconds to fly from one formation to the next
Config.Liftoff = 10.0              -- seconds to climb at the start and land at the end

-- A small drone model under each light, only for players close by. Set Enabled = false to draw lights only.
Config.Props = { Enabled = true, Model = 'ch_prop_casino_drone_02a', Distance = 150.0, Max = 40 }

Config.Blip = { Enabled = true, Sprite = 627, Colour = 3, Scale = 0.9 }
Config.Announce = true             -- tell everyone when a show starts
Config.MaxTextLength = 40          -- custom message, across all lines
Config.StartCooldown = 10          -- seconds between starts

-- Shows only run when it is dark, by the game clock of rsg-weather (hours 0-23). A show still running
-- at To is ended. Set Enabled = false to allow shows at any time.
Config.Night = { Enabled = true, From = 21, To = 5 }

-- coords = the ground under the show, height = centre of the picture above it,
-- heading = the direction the audience looks when facing the show. Check these in game.
Config.Locations = {
    { id = 'legion',   label = 'Legion Square', coords = vector3(195.0, -934.0, 30.7),    height = 110.0, heading = 340.0 },
    { id = 'pier',     label = 'Del Perro Pier', coords = vector3(-1850.0, -1231.0, 8.6), height = 110.0, heading = 140.0 },
    { id = 'vinewood', label = 'Vinewood Hills', coords = vector3(686.0, 577.0, 130.5),   height = 100.0, heading = 340.0 },
    { id = 'airport',  label = 'Airport',        coords = vector3(-1336.0, -3044.0, 13.9), height = 120.0, heading = 330.0 },
}

-- Colours: a fixed { r, g, b } or 'rainbow', 'wave', 'twinkle'
Config.Colours = {
    teal = { 45, 212, 191 }, orange = { 251, 146, 60 }, white = { 255, 255, 255 }, blue = { 60, 130, 255 },
    gold = { 255, 200, 60 }, pink = { 255, 90, 200 }, red = { 255, 50, 50 }, purple = { 170, 90, 255 },
}

-- Displays. Each step: shape (ring, sphere, heart, star, spiral, helix, torus, cube, wave, text),
-- time in seconds (includes the transition), colour, spin (degrees per second), text (use | for a new line).
Config.Shows = {
    { id = 'classic', label = 'Classic show', steps = {
        { shape = 'ring',   time = 18, colour = 'rainbow', spin = 8 },
        { shape = 'sphere', time = 20, colour = 'wave',    spin = 20 },
        { shape = 'helix',  time = 20, colour = 'teal',    spin = 30 },
        { shape = 'torus',  time = 20, colour = 'rainbow', spin = 25 },
        { shape = 'star',   time = 18, colour = 'gold' },
        { shape = 'text',   time = 20, colour = 'white',   text = 'LOS SANTOS' },
    } },
    { id = 'newyear', label = 'New Year', steps = {
        { shape = 'text', time = 9,  colour = 'gold',    text = '3' },
        { shape = 'text', time = 9,  colour = 'orange',  text = '2' },
        { shape = 'text', time = 9,  colour = 'red',     text = '1' },
        { shape = 'text', time = 25, colour = 'twinkle', text = 'HAPPY|NEW YEAR' },
        { shape = 'star', time = 18, colour = 'gold' },
        { shape = 'sphere', time = 18, colour = 'rainbow', spin = 25 },
    } },
    { id = 'love', label = 'Hearts', steps = {
        { shape = 'heart', time = 25, colour = 'red' },
        { shape = 'spiral', time = 20, colour = 'pink', spin = 15 },
        { shape = 'heart', time = 25, colour = 'twinkle' },
    } },
    { id = 'abstract', label = 'Shapes', steps = {
        { shape = 'cube',   time = 22, colour = 'blue', spin = 20 },
        { shape = 'wave',   time = 22, colour = 'wave' },
        { shape = 'spiral', time = 22, colour = 'purple', spin = 25 },
    } },
}

Config.LogStart = true
Config.LogStop = true
