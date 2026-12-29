local show          -- { show, location, colour, text, started, length }
local lastStart = -100000

local function allowed(src)
    if src == 0 then return true end
    for _, ace in ipairs(Config.Ace) do
        if IsPlayerAceAllowed(src, ace) then return true end
    end
    return false
end

local function find(list, id)
    for _, v in ipairs(list) do if v.id == id then return v end end
end

-- Without rsg-weather there is no shared clock to check, so shows are then allowed at any time.
local function isDark()
    local night = Config.Night
    if not night.Enabled then return true end
    local ok, hour = pcall(function() return (exports['rsg-weather']:GetTime()) end)
    if not ok or type(hour) ~= 'number' then return true end
    if night.From <= night.To then return hour >= night.From and hour < night.To end
    return hour >= night.From or hour < night.To
end

local function snapshot()
    if not show then return nil end
    return { show = show.show, location = show.location, colour = show.colour, text = show.text,
             elapsed = GetGameTimer() - show.started }
end

local function log(event, src, title, fields)
    exports['rsg-core']:Log('droneshow', event, { src = src ~= 0 and src or nil, title = title, level = 'admin', fields = fields })
end

local function stop(src, title)
    if not show then return end
    local where = show.location
    show = nil
    TriggerClientEvent('rsg-droneshow:client:stop', -1)
    if src and Config.LogStop then log('stop', src, title or 'Drone show stopped', { { name = 'Location', value = where } }) end
end

local function start(src, data)
    local location = find(Config.Locations, data.location)
    local def = find(Config.Shows, data.show)
    local custom = data.show == 'custom'
    if not location or not (def or custom) then return false, 'err_invalid' end

    if not isDark() then return false, 'err_light' end

    local colour = data.colour
    if colour ~= 'rainbow' and colour ~= 'wave' and colour ~= 'twinkle' and not Config.Colours[colour] then colour = nil end

    local text
    if custom then
        if type(data.text) ~= 'string' or #data.text > 200 then return false, 'err_text' end
        text = Formations.Clean(data.text)
        if #text > Config.MaxTextLength or not text:match('[^ |]') then return false, 'err_text' end
    end

    local now = GetGameTimer()
    if now - lastStart < Config.StartCooldown * 1000 then return false, 'err_cooldown' end
    lastStart = now

    local length = Config.Liftoff * 2 + Config.Transition
    if custom then
        length = length + 60
    else
        for _, step in ipairs(def.steps) do length = length + step.time end
    end

    show = { show = data.show, location = location.id, colour = colour, text = text, started = now }
    local this = show
    SetTimeout(math.floor(length * 1000), function() if show == this then show = nil end end)
    CreateThread(function()   -- end the show when it gets light, also after an admin changes the time
        while show == this do
            if not isDark() then return stop(0, 'Drone show ended because it is light') end
            Wait(2000)
        end
    end)

    TriggerClientEvent('rsg-droneshow:client:start', -1, snapshot())
    if Config.Announce then
        TriggerClientEvent('rsg-core:client:notify', -1, L('announce', location.label))
    end
    if Config.LogStart then
        log('start', src, 'Drone show started', {
            { name = 'Location', value = location.label },
            { name = 'Display', value = def and def.label or 'Custom message' },
            text and { name = 'Text', value = text } or nil,
        })
    end
    return true
end

Callback.register('open', function(src)
    if not allowed(src) then return { err = 'err_permission' } end
    return { ok = true, running = show ~= nil, dark = isDark() }
end)

Callback.register('start', function(src, data)
    if not allowed(src) then return { err = 'err_permission' } end
    if type(data) ~= 'table' then return { err = 'err_invalid' } end
    local ok, err = start(src, data)
    return { ok = ok, err = err }
end)

Callback.register('stop', function(src)
    if not allowed(src) then return { err = 'err_permission' } end
    stop(src)
    return { ok = true }
end)

Callback.register('sync', function() return snapshot() end)

-- Other resources (events, nightclubs) can run shows:
exports('StartShow', function(showId, locationId, colour, text)
    return (start(0, { show = showId, location = locationId, colour = colour, text = text }))
end)
exports('StopShow', function() stop(0) end)
