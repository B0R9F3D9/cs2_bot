local json = require("helpers.json")

local helpers = {
	math = require("helpers.math"),
	astar = require("helpers.astar"),
}

local CELL_SIZE = 256

--- Builds a spatial grid from nav areas for fast position lookup.
--- @param areas NavArea[]
--- @return SpatialGrid
local function build_spatial_grid(areas)
	local cells = {}
	local min_x, min_y = math.huge, math.huge

	-- first pass: find world origin so all coords become positive
	for _, area in pairs(areas) do
		local bb = area.bbox
		if bb.x_min < min_x then min_x = bb.x_min end
		if bb.y_min < min_y then min_y = bb.y_min end
	end

	-- second pass: insert each area into every cell its bbox overlaps
	for id, area in pairs(areas) do
		local bb = area.bbox

		local cx0 = math.floor((bb.x_min - min_x) / CELL_SIZE)
		local cy0 = math.floor((bb.y_min - min_y) / CELL_SIZE)
		local cx1 = math.floor((bb.x_max - min_x) / CELL_SIZE)
		local cy1 = math.floor((bb.y_max - min_y) / CELL_SIZE)

		for cx = cx0, cx1 do
			for cy = cy0, cy1 do
				local key = cx * 100000 + cy
				if not cells[key] then
					cells[key] = {}
				end
				local cell = cells[key]
				cell[#cell + 1] = id
			end
		end
	end

	return {
		cells     = cells,
		min_x     = min_x,
		min_y     = min_y,
		cell_size = CELL_SIZE,
	}
end

--- Processes and converts raw JsonNavAreas into NavArea tables
--- @param json_areas JsonNavAreas
--- @return NavArea[]
local function process_nav_areas(json_areas)
	local areas = {}

	for _, old_area in pairs(json_areas) do
		--- @type NavArea
		local new_area = {
			area_id = old_area.area_id,
			hull_index = old_area.hull_index,
			dynamic_attribute_flags = old_area.dynamic_attribute_flags,
			connections = old_area.connections,
			ladders_above = old_area.ladders_above,
			ladders_below = old_area.ladders_below,
			corners = {},
			bbox = {
				x_min = math.huge,
				x_max = -math.huge,
				y_min = math.huge,
				y_max = -math.huge,
			},
			baked = {},
		}

		for i, c in ipairs(old_area.corners) do
			new_area.corners[i] = vec3_t(c.x, c.y, c.z) -- TODO: prob sort CCW or CW
		end

		new_area.bbox = helpers.math.calculate_bbox(new_area.corners)

		-- bake triangles depending on corner count
		local co = new_area.corners
		local n = #co
		if n == 3 then
			local t = helpers.math.bake_triangle(co[1], co[2], co[3])
			if t then new_area.baked[1] = t end
		elseif n == 4 then
			local t1 = helpers.math.bake_triangle(co[1], co[2], co[3])
			local t2 = helpers.math.bake_triangle(co[1], co[3], co[4])
			if t1 then new_area.baked[1] = t1 end
			if t2 then new_area.baked[2] = t2 end
		end

		areas[new_area.area_id] = new_area
	end

	return areas
end

--- Loads nav areas from a JSON file and returns them as a table
---
--- @param map_name string name of the map for which to load nav areas
--- @return NavArea[]? areas, string? err table of nav areas, or nil on error
local function load_nav_areas(map_name)
	local path = get_game_directory() .. "\\nix\\scripts\\navs\\" .. map_name .. ".json"

	local f = io.open(path, "r")
	if not f then
		return nil, "File not found, path: " .. path
	end

	local raw = f:read("*all")
	f:close()

	local ok, data = pcall(json.decode, raw)
	if not ok then
		return nil, "JSON decode error: " .. tostring(data)
	end

	---@cast data JsonNavAreas?

	if not data then
		return nil, "Empty JSON"
	end

	if not data.areas then
		return nil, "JSON does not contain 'areas' field"
	end

	---@type JsonNavAreas
	local json_areas = data.areas

	return process_nav_areas(json_areas)
end

---- Finds the nav area ID that contains the given player position.
--- @param pos   vec3_t
--- @param areas NavArea[]
--- @param grid  SpatialGrid
--- @return number|nil
local function find_nav_area(pos, areas, grid)
	local px, py = pos.x, pos.y

	local cx = math.floor((px - grid.min_x) / grid.cell_size)
	local cy = math.floor((py - grid.min_y) / grid.cell_size)
	local candidates = grid.cells[cx * 100000 + cy]

	-- pos is outside the map entirely
	if not candidates then return nil end

	for i = 1, #candidates do
		local area = areas[candidates[i]]
		local bb = area.bbox

		-- first do a quick AABB check before the more expensive point-in-polygon test
		if px >= bb.x_min and px <= bb.x_max and py >= bb.y_min and py <= bb.y_max then
			local baked = area.baked
			for j = 1, #baked do
				if helpers.math.is_inside_baked(px, py, baked[j]) then
					return candidates[i]
				end
			end
		end
	end

	return nil
end

--- Finds a path between two world positions.
--- @param from    vec3_t     start position in world space
--- @param to      vec3_t     goal position in world space
--- @param areas   NavArea[]
--- @param grid    SpatialGrid
--- @return vec3_t[]|nil waypoints, string|nil err
local function find_path(from, to, areas, grid)
	local start_id = find_nav_area(from, areas, grid)
	if not start_id then
		return nil, "start position is outside nav mesh"
	end

	local goal_id = find_nav_area(to, areas, grid)
	if not goal_id then
		return nil, "goal position is outside nav mesh"
	end

	local area_path = helpers.astar.find_path(start_id, goal_id, areas)
	if not area_path then
		return nil, "no path found between areas "
				.. start_id .. " and " .. goal_id
	end

	local waypoints       = helpers.astar.path_to_waypoints(area_path, areas)
	waypoints[1]          = from
	waypoints[#waypoints] = to

	return waypoints
end

return {
	load_nav_areas = load_nav_areas,
	build_spatial_grid = build_spatial_grid,
	find_nav_area = find_nav_area,
	find_path = find_path,
}
