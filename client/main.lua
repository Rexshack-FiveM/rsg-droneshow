local show        -- running show on this client
local blip
local props = {}
local PROP = joaat(Config.Props.Model)
local requested -- true while this resource holds the drone model

local function find(list, id)
    for _, v in ipairs(list) do if v.id == id then return v end end
end

local function clearProps()
    for i, obj in pairs(props) do DeleteEntity(obj) props[i] = nil end
    if requested then SetModelAsNoLongerNeeded(PROP) requested = nil end
end

-- The drone model, loaded in the background: true once it can be used.
local function propReady()
    if HasModelLoaded(PROP) then return true end
    if requested == nil then
        requested = IsModelInCdimage(PROP)
        if requested then RequestModel(PROP) end
    end
    return false
end

local function stop()
    show = nil
    if blip then RemoveBlip(blip) blip = nil end
    clearProps()
end

local function ease(t)
    t = t < 0 and 0 or t > 1 and 1 or t
    return t * t * (3 - 2 * t)
end

local function hsv(h)
    local i = math.floor(h * 6) % 6
    local f = h * 6 - math.floor(h * 6)
    local q, t = math.floor(255 * (1 - f)), math.floor(255 * f)
    if i == 0 then return 255, t, 0 elseif i == 1 then return q, 255, 0 elseif i == 2 then return 0, 255, t
    elseif i == 3 then return 0, q, 255 elseif i == 4 then return t, 0, 255 end
    return 255, 0, q
end

local function colourOf(name, i, pos, now)
    if name == 'rainbow' then return hsv((i / Config.Drones + now * 0.05) % 1.0) end
    if name == 'wave' then return hsv((0.45 + 0.2 * math.sin(pos / 20 - now * 2)) % 1.0) end
    if name == 'twinkle' then
        local s = math.sin(now * 5 + i * 12.9898)
        if s > 0.7 then return 255, 255, 255 end
        return 255, 190, 60
    end
    local c = Config.Colours[name] or Config.Colours.white
    return c[1], c[2], c[3]
end

local function begin(data)
    stop()
    local location = find(Config.Locations, data.location)
    local def = find(Config.Shows, data.show)
    if data.show == 'custom' then def = { steps = { { shape = 'text', time = 60, text = data.text, colour = 'white' } } } end
    if not location or not def then return end

    local n = Config.Drones
    local steps, at = {}, Config.Liftoff
    for _, step in ipairs(def.steps) do
        steps[#steps + 1] = { from = at, time = step.time, spin = step.spin or 0, shape = step.shape,
                              colour = data.colour or step.colour, points = Formations.Build(step, n, Config.Scale) }
        at = at + step.time
    end

    -- launch grid on the ground
    local pad, cols = {}, math.ceil(math.sqrt(n))
    for i = 0, n - 1 do
        pad[i + 1] = { ((i % cols) - cols / 2) * 2.0, -location.height + 1.0, ((i // cols) - cols / 2) * 2.0, true }
    end

    local h = math.rad(location.heading)
    show = {
        started = GetGameTimer() - data.elapsed,
        location = location, steps = steps, pad = pad, finish = at + Config.Transition,
        rx = math.cos(h), ry = math.sin(h), fx = -math.sin(h), fy = math.cos(h),
    }

    if Config.Blip.Enabled then
        blip = AddBlipForCoord(location.coords.x, location.coords.y, location.coords.z)
        SetBlipSprite(blip, Config.Blip.Sprite)
        SetBlipColour(blip, Config.Blip.Colour)
        SetBlipScale(blip, Config.Blip.Scale)
        BeginTextCommandSetBlipName('STRING')
        AddTextComponentSubstringPlayerName(L('blip'))
        EndTextCommandSetBlipName(blip)
    end
end

-- Position of drone i inside a step, with the step's spin applied.
local function inStep(step, i, t)
    local p = step.points[i]
    if step.spin == 0 then return p[1], p[2], p[3], p[4] end
    local a = math.rad(step.spin * math.max(0, t - step.from - Config.Transition))
    local c, s = math.cos(a), math.sin(a)
    if step.shape == 'spiral' then   -- turns in the picture plane
        return p[1] * c - p[2] * s, p[1] * s + p[2] * c, p[3], p[4]
    end
    return p[1] * c - p[3] * s, p[2], p[1] * s + p[3] * c, p[4]
end

local function frame(t)
    local steps = show.steps
    local land = show.finish
    local index = 0
    for k, step in ipairs(steps) do if t >= step.from then index = k end end

    local loc = show.location
    local cx, cy, cz = loc.coords.x, loc.coords.y, loc.coords.z + loc.height
    local cam = GetFinalRenderedCamCoord()
    local near = Config.Props.Enabled and #(cam - vector3(cx, cy, cz)) < Config.Props.Distance + 80.0 and propReady()
    local size = Config.LightSize
    local now = t
    local used = 0

    for i = 1, Config.Drones do
        local x, z, y, lit, colour
        if t >= land then
            local a, k = steps[#steps], ease((t - land) / Config.Liftoff)
            local ax, az, ay = inStep(a, i, land)
            local p = show.pad[i]
            x, z, y, lit, colour = ax + (p[1] - ax) * k, az + (p[2] - az) * k, ay + (p[3] - ay) * k, true, a.colour
        elseif index == 0 then
            -- lift off into the first formation
            local k = ease(t / Config.Liftoff)
            local p, q = show.pad[i], steps[1].points[i]
            x, z, y = p[1] + (q[1] - p[1]) * k, p[2] + (q[2] - p[2]) * k, p[3] + (q[3] - p[3]) * k
            lit, colour = true, steps[1].colour
        else
            local step = steps[index]
            x, z, y, lit = inStep(step, i, t)
            colour = step.colour
            local k = (t - step.from) / Config.Transition
            if index > 1 and k < 1 then
                local prev = steps[index - 1]
                local ax, az, ay, was = inStep(prev, i, step.from)
                k = ease(k)
                x, z, y = ax + (x - ax) * k, az + (z - az) * k, ay + (y - ay) * k
                lit = lit or (was and k < 0.5)
            end
        end

        local wx = cx + show.rx * x + show.fx * y
        local wy = cy + show.ry * x + show.fy * y
        local wz = cz + z

        if lit then
            local r, g, b = colourOf(colour, i, x, now)
            DrawMarker(28, wx, wy, wz, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, size, size, size, r, g, b, 230,
                false, false, 2, false, nil, nil, false)
        end

        if near and used < Config.Props.Max and #(cam - vector3(wx, wy, wz)) < Config.Props.Distance then
            used = used + 1
            local obj = props[used]
            if not obj then
                obj = CreateObjectNoOffset(PROP, wx, wy, wz - 0.4, false, false, false)
                if obj ~= 0 then
                    SetEntityCollision(obj, false, false)
                    FreezeEntityPosition(obj, true)
                    props[used] = obj
                end
            end
            if obj ~= 0 then SetEntityCoordsNoOffset(obj, wx, wy, wz - 0.4, false, false, false) end
        end
    end

    for i = used + 1, Config.Props.Max do
        if props[i] then DeleteEntity(props[i]) props[i] = nil end
    end
end

CreateThread(function()
    while true do
        local wait = 500
        if show then
            local t = (GetGameTimer() - show.started) / 1000.0
            if t >= show.finish + Config.Liftoff then
                stop()
            elseif #(GetFinalRenderedCamCoord() - show.location.coords) <= Config.RenderDistance then
                wait = 0
                frame(t)
            else
                clearProps()
            end
        end
        Wait(wait)
    end
end)

RegisterNetEvent('rsg-droneshow:client:start', begin)
RegisterNetEvent('rsg-droneshow:client:stop', stop)

local function sync()
    CreateThread(function()
        Wait(2000)
        local data = Callback.await('sync')
        if data then begin(data) end
    end)
end
RegisterNetEvent('rsg-core:client:playerLoaded', sync)
AddEventHandler('onClientResourceStart', function(res) if res == GetCurrentResourceName() then sync() end end)
AddEventHandler('onResourceStop', function(res) if res == GetCurrentResourceName() then stop() end end)
