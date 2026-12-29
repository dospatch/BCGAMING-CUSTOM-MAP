Config = {}

Config.Brand = {
    name = 'BCGAMING',
    subtitle = 'SAN ANDREAS OPERATIONS MAP',
    navy = '#071426',
    gold = '#c8a34a'
}

Config.Commands = {
    open = 'bcmap',
    postal = 'postal',
    captureCoords = 'bcmapcoords'
}

Config.KeyMapping = 'F7'

-- These permissions are ACE permissions. Grant them in server.cfg only to
-- trusted groups. Never grant access based on a client-supplied role.
Config.Permissions = {
    editor = 'bcgaming.map.admin',
    dispatch = 'bcgaming.map.dispatch',
    businessEditor = 'bcgaming.map.business'
}

Config.Integrations = {
    -- Reads the existing BC-MDT tables only when enabled. Requires oxmysql.
    -- Does not alter BC-MDT tables or records.
    bcmdt = false
}

Config.Dispatch = {
    maxCalls = 40,
    maxUnits = 60
}

Config.Postal = {
    -- Empty until a properly sourced and in-game-verified dataset is added.
    displayNearest = true,
    refreshMs = 1500
}

Config.Map = {
    -- A real coordinate-aligned San Andreas base map will be added after
    -- selecting/licensing artwork and validating its world-to-pixel transform.
    initialZoom = 1.0,
    maxMarkers = 500
}

Config.DataFiles = {
    postals = 'data/postals.json',
    pois = 'data/pois.json',
    zones = 'data/zones.json',
    businesses = 'data/businesses.json',
    roads = 'data/roads.json',
    buildings = 'data/buildings.json',
    jurisdictions = 'data/jurisdictions.json'
}
