local mapOpen = false
local pending = {}
local requestId = 0
local lastPostal = nil

local function notify(message)
    BeginTextCommandThefeedPost('STRING')
    AddTextComponentSubstringPlayerName(message)
    EndTextCommandThefeedPostTicker(false, false)
end

local function requestServer(eventName, payload, cb)
    requestId = requestId + 1
    pending[requestId] = cb
    TriggerServerEvent(eventName, requestId, payload or {})
end

local function setMapOpen(state)
    mapOpen = state
    SetNuiFocus(state, state)
    SendNUIMessage({ action = state and 'open' or 'close' })
    if state then
        requestServer('bcgaming-map:server:getMapData', {}, function(result)
            SendNUIMessage({ action = 'mapData', data = result or {} })
        end)
    end
end

RegisterCommand(Config.Commands.open, function()
    setMapOpen(not mapOpen)
end, false)

RegisterKeyMapping(Config.Commands.open, 'Open BCGAMING San Andreas Map', 'keyboard', Config.KeyMapping)

RegisterCommand(Config.Commands.postal, function()
    local coords = GetEntityCoords(PlayerPedId())
    TriggerServerEvent('bcgaming-map:server:nearestPostal', { x = coords.x, y = coords.y, z = coords.z })
end, false)

-- Developer utility: prints a copyable GTA world-coordinate capture to F8.
-- This is read-only and local to the invoking client; it never writes postal data.
RegisterCommand(Config.Commands.captureCoords or 'bcmapcoords', function()
    local ped = PlayerPedId()
    local coords = GetEntityCoords(ped)
    local streetHash, crossingHash = GetStreetNameAtCoord(coords.x, coords.y, coords.z)
    local capture = {
        x = tonumber(('%0.3f'):format(coords.x)),
        y = tonumber(('%0.3f'):format(coords.y)),
        z = tonumber(('%0.3f'):format(coords.z)),
        heading = tonumber(('%0.2f'):format(GetEntityHeading(ped))),
        street = GetStreetNameFromHashKey(streetHash),
        crossStreet = crossingHash ~= 0 and GetStreetNameFromHashKey(crossingHash) or nil,
        zone = GetNameOfZone(coords.x, coords.y, coords.z),
        captureType = 'candidate-only-not-verified'
    }
    print(('[BCGAMING MAP COORD CAPTURE] %s'):format(json.encode(capture)))
    notify('Coordinate capture printed to F8. This is a candidate, not a verified postal.')
end, false)

RegisterNetEvent('bcgaming-map:client:response', function(id, result)
    local cb = pending[id]
    if cb then
        pending[id] = nil
        cb(result or {})
    end
end)

RegisterNetEvent('bcgaming-map:client:postal', function(result)
    if not result or not result.found then
        notify('No verified postal dataset is installed yet.')
        return
    end
    lastPostal = result.code
    notify(('Nearest postal: %s (%s m)'):format(result.code, math.floor(result.distance or 0)))
end)

RegisterNUICallback('close', function(_, cb)
    setMapOpen(false)
    cb({ ok = true })
end)

RegisterNUICallback('refresh', function(_, cb)
    requestServer('bcgaming-map:server:getMapData', {}, function(result)
        cb(result or {})
    end)
end)

RegisterNUICallback('getDispatch', function(_, cb)
    requestServer('bcgaming-map:server:getDispatch', {}, function(result)
        cb(result or { available = false, calls = {}, units = {} })
    end)
end)

RegisterNUICallback('createMapItem', function(data, cb)
    requestServer('bcgaming-map:server:createMapItem', data or {}, function(result)
        cb(result or { ok = false, error = 'No response' })
    end)
end)

RegisterNUICallback('setWaypoint', function(data, cb)
    local x, y = tonumber(data and data.x), tonumber(data and data.y)
    if not x or not y or math.abs(x) > 10000 or math.abs(y) > 10000 then
        cb({ ok = false })
        return
    end
    SetNewWaypoint(x + 0.0, y + 0.0)
    cb({ ok = true })
end)

CreateThread(function()
    while true do
        if Config.Postal.displayNearest then
            local coords = GetEntityCoords(PlayerPedId())
            TriggerServerEvent('bcgaming-map:server:nearestPostal', { x = coords.x, y = coords.y, z = coords.z, silent = true })
        end
        Wait(Config.Postal.refreshMs or 1500)
    end
end)

RegisterNetEvent('bcgaming-map:client:postalHud', function(result)
    if result and result.found then
        lastPostal = result.code
        SendNUIMessage({ action = 'postal', code = result.code })
    end
end)

AddEventHandler('onResourceStop', function(resource)
    if resource == GetCurrentResourceName() and mapOpen then
        SetNuiFocus(false, false)
    end
end)
