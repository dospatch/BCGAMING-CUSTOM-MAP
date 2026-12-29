local rate = {}

local function permitted(src, permission)
    return src == 0 or IsPlayerAceAllowed(src, permission)
end

local function rateAllowed(src, bucket, interval)
    local now = GetGameTimer()
    rate[src] = rate[src] or {}
    local previous = rate[src][bucket] or 0
    if previous > 0 and now - previous < interval then return false end
    rate[src][bucket] = now
    return true
end

local function readData(key)
    local path = Config.DataFiles[key]
    if not path then return { items = {} } end
    local raw = LoadResourceFile(GetCurrentResourceName(), path)
    if not raw then return { items = {} } end
    local ok, decoded = pcall(json.decode, raw)
    if not ok or type(decoded) ~= 'table' then return { items = {} } end
    return decoded
end

local function appendAudit(actor, action, details)
    local raw = LoadResourceFile(GetCurrentResourceName(), 'data/audit.json')
    local ok, store = pcall(json.decode, raw or '{"schemaVersion":1,"entries":[]}')
    if not ok or type(store) ~= 'table' then store = { schemaVersion = 1, entries = {} } end
    store.entries = store.entries or {}
    store.entries[#store.entries + 1] = {
        actor = actor,
        action = action,
        details = details or {},
        at = os.date('!%Y-%m-%dT%H:%M:%SZ')
    }
    while #store.entries > 500 do table.remove(store.entries, 1) end
    local encoded = json.encode(store)
    return SaveResourceFile(GetCurrentResourceName(), 'data/audit.json', encoded, -1)
end

local function writeData(key, value)
    local path = Config.DataFiles[key]
    if not path then return false end
    local ok, encoded = pcall(json.encode, value)
    if not ok then return false end
    return SaveResourceFile(GetCurrentResourceName(), path, encoded, -1)
end

local function cleanString(value, max)
    if type(value) ~= 'string' then return nil end
    value = value:gsub('^%s+', ''):gsub('%s+$', '')
    if value == '' or #value > max then return nil end
    return value
end

RegisterNetEvent('bcgaming-map:server:getMapData', function(id)
    local src = source
    if type(id) ~= 'number' then return end
    if not rateAllowed(src, 'mapdata', 500) then
        TriggerClientEvent('bcgaming-map:client:response', src, id, { ok = false, error = 'Rate limited' })
        return
    end

    local payload = {
        ok = true,
        brand = Config.Brand,
        postal = readData('postals'),
        pois = readData('pois'),
        zones = readData('zones'),
        businesses = readData('businesses'),
        roads = readData('roads'),
        buildings = readData('buildings'),
        jurisdictions = readData('jurisdictions'),
        permissions = {
            editor = permitted(src, Config.Permissions.editor),
            dispatch = permitted(src, Config.Permissions.dispatch),
            businessEditor = permitted(src, Config.Permissions.businessEditor)
        },
        mapArtworkStatus = 'pending-coordinate-aligned-base-map'
    }
    TriggerClientEvent('bcgaming-map:client:response', src, id, payload)
end)

RegisterNetEvent('bcgaming-map:server:nearestPostal', function(coords)
    local src = source
    if type(coords) ~= 'table' or type(coords.x) ~= 'number' or type(coords.y) ~= 'number' then return end
    if math.abs(coords.x) > 10000 or math.abs(coords.y) > 10000 then return end
    if not rateAllowed(src, 'postal', 1000) then return end

    local data = readData('postals')
    local nearest, nearestDistance
    for _, item in ipairs(data.postals or {}) do
        local x, y = tonumber(item.x), tonumber(item.y)
        if x and y and type(item.code) == 'string' and item.verified == true then
            local dx, dy = coords.x - x, coords.y - y
            local distance = math.sqrt(dx * dx + dy * dy)
            if not nearestDistance or distance < nearestDistance then
                nearest, nearestDistance = item, distance
            end
        end
    end

    local result = { found = nearest ~= nil }
    if nearest then
        result.code = nearest.code
        result.distance = nearestDistance
    end
    if coords.silent then
        TriggerClientEvent('bcgaming-map:client:postalHud', src, result)
    else
        TriggerClientEvent('bcgaming-map:client:postal', src, result)
    end
end)

RegisterNetEvent('bcgaming-map:server:createMapItem', function(id, data)
    local src = source
    if type(id) ~= 'number' then return end
    if not permitted(src, Config.Permissions.editor) then
        TriggerClientEvent('bcgaming-map:client:response', src, id, { ok = false, error = 'Not authorized' })
        return
    end
    if not rateAllowed(src, 'editor', 1500) then
        TriggerClientEvent('bcgaming-map:client:response', src, id, { ok = false, error = 'Please wait before another edit' })
        return
    end
    if type(data) ~= 'table' then
        TriggerClientEvent('bcgaming-map:client:response', src, id, { ok = false, error = 'Invalid request' })
        return
    end

    local kind = data.kind
    local fileKey = kind == 'poi' and 'pois' or (kind == 'zone' and 'zones' or nil)
    local label = cleanString(data.label, 80)
    local x, y = tonumber(data.x), tonumber(data.y)
    if not fileKey or not label or not x or not y or math.abs(x) > 10000 or math.abs(y) > 10000 then
        TriggerClientEvent('bcgaming-map:client:response', src, id, { ok = false, error = 'Invalid item fields' })
        return
    end

    local store = readData(fileKey)
    store.items = store.items or {}
    if #store.items >= (Config.Map.maxMarkers or 500) then
        TriggerClientEvent('bcgaming-map:client:response', src, id, { ok = false, error = 'Map item limit reached' })
        return
    end
    local item = {
        id = ('%s-%s-%s'):format(kind, os.time(), math.random(1000, 9999)),
        label = label,
        x = x,
        y = y,
        createdBy = GetPlayerName(src) or 'Console',
        createdAt = os.date('!%Y-%m-%dT%H:%M:%SZ'),
        verification = 'admin-entered-unverified'
    }
    store.items[#store.items + 1] = item
    if not writeData(fileKey, store) then
        TriggerClientEvent('bcgaming-map:client:response', src, id, { ok = false, error = 'Could not save map data' })
        return
    end
    local actor = GetPlayerName(src) or 'Console'
    appendAudit(actor, 'map_item.create', { kind = kind, id = item.id, label = label, x = x, y = y })
    print(('[bcgaming-map] %s created map %s: %s'):format(actor, kind, label))
    TriggerClientEvent('bcgaming-map:client:response', src, id, { ok = true, item = item })
end)

RegisterNetEvent('bcgaming-map:server:getDispatch', function(id)
    local src = source
    if type(id) ~= 'number' then return end
    if not permitted(src, Config.Permissions.dispatch) then
        TriggerClientEvent('bcgaming-map:client:response', src, id, { available = false, error = 'Not authorized', calls = {}, units = {} })
        return
    end
    if not Config.Integrations.bcmdt then
        TriggerClientEvent('bcgaming-map:client:response', src, id, { available = false, error = 'BC-MDT adapter is disabled', calls = {}, units = {} })
        return
    end
    if GetResourceState('oxmysql') ~= 'started' then
        TriggerClientEvent('bcgaming-map:client:response', src, id, { available = false, error = 'oxmysql is not started', calls = {}, units = {} })
        return
    end

    local ok, calls, units = pcall(function()
        local activeCalls = exports.oxmysql:query_async(
            'SELECT id, call_number, title, call_type, location, priority, status, assigned_callsign, assigned_officer FROM bc_mdt_calls WHERE status <> ? ORDER BY created_at DESC LIMIT ?',
            { 'Closed', Config.Dispatch.maxCalls or 40 }
        ) or {}
        local activeUnits = exports.oxmysql:query_async(
            'SELECT callsign, officer_name, job, status, source_id FROM bc_mdt_units WHERE on_duty = 1 ORDER BY callsign ASC LIMIT ?',
            { Config.Dispatch.maxUnits or 60 }
        ) or {}
        return activeCalls, activeUnits
    end)

    if not ok then
        TriggerClientEvent('bcgaming-map:client:response', src, id, { available = false, error = 'BC-MDT data could not be read', calls = {}, units = {} })
        return
    end

    local safeUnits = {}
    for _, unit in ipairs(units) do
        local coords
        local playerSource = tonumber(unit.source_id)
        if playerSource and GetPlayerName(playerSource) then
            local ped = GetPlayerPed(playerSource)
            if ped and ped ~= 0 then
                local pos = GetEntityCoords(ped)
                coords = { x = pos.x, y = pos.y, z = pos.z }
            end
        end
        safeUnits[#safeUnits + 1] = {
            callsign = unit.callsign,
            officer = unit.officer_name,
            department = unit.job,
            status = unit.status,
            coords = coords
        }
    end

    TriggerClientEvent('bcgaming-map:client:response', src, id, {
        available = true,
        calls = calls,
        units = safeUnits
    })
end)

AddEventHandler('playerDropped', function()
    rate[source] = nil
end)
