local json = require("helpers.json")
local math_helper = require("helpers.math")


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
		}

		for i, c in ipairs(old_area.corners) do
			new_area.corners[i] = vec3_t(c.x, c.y, c.z) -- TODO: prob sort CCW or CW
		end

		new_area.bbox = math_helper.calculate_bbox(new_area.corners)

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

--- Finds the nav area ID that contains the given player position.
--- @param pos vec3_t position to test
--- @param areas NavArea[] mapping area id strings to area tables
--- @return number|nil area id as a number if found, otherwise nil
local function find_nav_area(pos, areas)
	local px, py = pos.x, pos.y

	for id = 1, #areas do
		local area = areas[id]
		local bb = area.bbox

		-- cheap AABB check first — 4 comparisons vs expensive triangle math
		if px >= bb.x_min and px <= bb.x_max and py >= bb.y_min and py <= bb.y_max then
			local corners = area.corners
			local corners_count = #corners

			if corners_count == 3 then
				if math_helper.is_inside_triangle(pos, corners[1], corners[2], corners[3]) then
					return id
				end
			elseif corners_count == 4 then
				if math_helper.is_inside_triangle(pos, corners[1], corners[2], corners[3]) or
						math_helper.is_inside_triangle(pos, corners[1], corners[3], corners[4]) then
					return id
				end
			end
		end
	end

	return nil
end

return {
	load_nav_areas = load_nav_areas,
	find_nav_area = find_nav_area,
}
