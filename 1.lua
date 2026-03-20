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

local function main()
    local entity = entitylist.get_entities("C_CSPlayerPawn", false)[1]
    local me = entitylist.get_local_player_pawn()

    local start_time = os.clock()
    local waypoints, path_err = helpers.nav.find_path(me:get_abs_origin(), entity:get_abs_origin(), nav_areas,
        spatial_grid)
    local end_time = os.clock()
    if not waypoints then
        helpers.logger.error("Pathfinding error: " .. path_err)
        return
    end

    if math.random() < 0.005 then -- log ~0.5% of paths to avoid spamming
        helpers.logger.info("Found path with " ..
            #waypoints .. " waypoints in " .. string.format("%.5f", end_time - start_time) .. " seconds")
    end

    for i = 1, #waypoints do
        local wp = waypoints[i]
        local wp_id = helpers.nav.find_nav_area(wp, nav_areas, spatial_grid)
        if math.random() < 0.0001 then -- log 0.01% of waypoint positions to avoid spamming
            helpers.logger.info(string.format("Waypoint %d: (%.1f, %.1f) - Area ID: %d", i, wp.x, wp.y, wp_id))
        end
    end
end

local timer = 0

register_callback('paint', function()
    main()
end)
