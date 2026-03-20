local ffi = require("ffi")

package.path = get_game_directory() .. "\\nix\\scripts\\" .. "?.lua;" ..
    get_game_directory() .. "\\nix\\scripts\\" .. "?\\init.lua;" ..
    package.path

local helpers = {
    math = require("helpers.math"),
    logger = require("helpers.logger"),
    nav = require("helpers.nav"),
}

local offsets = {
    hp = engine.get_netvar_offset("client.dll", "C_BaseEntity", "m_iHealth"),
    team = engine.get_netvar_offset("client.dll", "C_BaseEntity", "m_iTeamNum"),
}

local nav_areas, err = helpers.nav.load_nav_areas(engine.get_level_name())
if err or not nav_areas then
    helpers.logger.error("Failed to load nav data: " .. err)
    return
else
    helpers.logger.success("Loaded nav data")
end
local spatial_grid = helpers.nav.build_spatial_grid(nav_areas)

---@param entity base_entity_t
local function per_entity(entity)
    local hp = ffi.cast("int*", entity[offsets.hp])[0]
    local team = ffi.cast("int*", entity[offsets.team])[0]
    local abs_origin = entity:get_abs_origin()
    local area_id = helpers.nav.find_nav_area(abs_origin, nav_areas, spatial_grid) or -1

    local team_str = "?"
    if team == 3 then
        team_str = "CT"
    elseif team == 2 then
        team_str = "T"
    end

    if math.random() < 0.001 then -- log ~0.1% of updates to avoid spamming
        helpers.logger.info("Player on", team_str, "HP:", hp, "POS:", tostring(abs_origin), "AREA_ID:", area_id)
    end
end


local function main()
    -- local start_time = os.clock()
    local entities = entitylist.get_entities("C_CSPlayerPawn", false)

    for i = 1, #entities do
        per_entity(entities[i])
    end

    -- print("=======================")
    -- local end_time = os.clock()
    -- helpers.logger.info(string.format("Processed %d entities in %.5f seconds", #entities, end_time - start_time))
    -- print("=======================")
end

register_callback('paint', function()
    main()
end)
