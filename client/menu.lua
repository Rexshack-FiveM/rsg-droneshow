local isOpen = false

local function close()
    if not isOpen then return end
    isOpen = false
    SetNuiFocusKeepInput(false)
    SetNuiFocus(false, false)
    SendNUIMessage({ action = 'hide' })
end

local function message(key)
    if key == 'err_light' then return L(key, ('%02d:00'):format(Config.Night.From), ('%02d:00'):format(Config.Night.To)) end
    return L(key)
end

local function notify(key, kind) exports['rsg-core']:Notify(message(key), kind) end

local function list(source)
    local out = {}
    for _, v in ipairs(source) do out[#out + 1] = { id = v.id, label = v.label } end
    return out
end

RegisterCommand(Config.Command, function()
    if isOpen or IsNuiFocused() or IsPauseMenuActive() or IsEntityDead(PlayerPedId()) then return end
    local res = Callback.await('open')
    if not res or not res.ok then return notify(res and res.err or 'err_generic', 'error') end
    if isOpen or IsNuiFocused() then return end -- used twice, or another page opened, before the server answered
    local colours = {}
    for name in pairs(Config.Colours) do colours[#colours + 1] = name end
    table.sort(colours)
    for _, v in ipairs({ 'rainbow', 'wave', 'twinkle' }) do colours[#colours + 1] = v end

    isOpen = true
    SetNuiFocus(true, true)
    SetNuiFocusKeepInput(true)   -- push-to-talk keeps working
    SendNUIMessage({ action = 'show', labels = LocaleTable(), shows = list(Config.Shows),
        locations = list(Config.Locations), colours = colours, running = res.running,
        light = not res.dark and message('err_light') or nil, max = Config.MaxTextLength })
    CreateThread(function()
        while isOpen do
            DisableAllControlActions(0)
            EnableControlAction(0, 249, true)   -- push-to-talk
            if IsEntityDead(PlayerPedId()) then close() end
            Wait(0)
        end
    end)
end, false)

RegisterNUICallback('close', function(_, cb) close() cb('ok') end)
RegisterNUICallback('typing', function(data, cb)
    if isOpen then SetNuiFocusKeepInput(not (data and data.on == true)) end
    cb('ok')
end)
RegisterNUICallback('start', function(data, cb)
    cb('ok')
    local res = Callback.await('start', data)
    if res and res.ok then close() else notify(res and res.err or 'err_generic', 'error') end
end)
RegisterNUICallback('stop', function(_, cb)
    cb('ok')
    local res = Callback.await('stop')
    if res and res.ok then close() else notify(res and res.err or 'err_generic', 'error') end
end)
AddEventHandler('onResourceStop', function(res) if res == GetCurrentResourceName() then close() end end)
