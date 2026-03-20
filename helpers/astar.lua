local M = {}

-- min-heap (binary heap) keyed by f = g + h
local Heap = {}
Heap.__index = Heap

function Heap.new()
	return setmetatable({ data = {}, size = 0 }, Heap)
end

function Heap:push(item)
	local d = self.data
	local i = self.size + 1
	self.size = i
	d[i] = item
	-- sift up
	while i > 1 do
		local p = math.floor(i / 2)
		if d[p].f <= d[i].f then break end
		d[p], d[i] = d[i], d[p]
		i = p
	end
end

function Heap:pop()
	local d = self.data
	local top = d[1]
	local n = self.size
	d[1] = d[n]
	d[n] = nil
	self.size = n - 1
	-- sift down
	local i = 1
	local half = math.floor(self.size / 2)
	while i <= half do
		local l = i * 2
		local r = l + 1
		local smallest = (r <= self.size and d[r].f < d[l].f) and r or l
		if d[i].f <= d[smallest].f then break end
		d[i], d[smallest] = d[smallest], d[i]
		i = smallest
	end
	return top
end

-- heuristic: 2D euclidean distance between bbox centers
local function area_center(area)
	local bb = area.bbox
	return (bb.x_min + bb.x_max) * 0.5,
			(bb.y_min + bb.y_max) * 0.5
end

local function heuristic(a, b, areas)
	local ax, ay = area_center(areas[a])
	local bx, by = area_center(areas[b])
	local dx, dy = ax - bx, ay - by
	return math.sqrt(dx * dx + dy * dy)
end

-- edge cost: center-to-center distance (consistent + admissible)
local function edge_cost(from_id, to_id, areas)
	local ax, ay = area_center(areas[from_id])
	local bx, by = area_center(areas[to_id])
	local dx, dy = ax - bx, ay - by
	return math.sqrt(dx * dx + dy * dy)
end

-- reconstruct path by following came_from back to start
local function reconstruct(came_from, current)
	local path = {}
	while current do
		path[#path + 1] = current
		current = came_from[current]
	end
	-- reverse in-place
	local n = #path
	for i = 1, math.floor(n / 2) do
		path[i], path[n - i + 1] = path[n - i + 1], path[i]
	end
	return path
end

--- Find shortest path between two nav areas using A*.
--- @param start_id  number   area_id of start area
--- @param goal_id   number   area_id of goal area
--- @param areas     NavArea[] full areas table
--- @return number[]|nil      ordered list of area_ids, or nil if no path
function M.find_path(start_id, goal_id, areas)
	if start_id == goal_id then return { start_id } end
	if not areas[start_id] or not areas[goal_id] then return nil end

	local open      = Heap.new()
	local g_score   = { [start_id] = 0 }
	local came_from = {}
	local closed    = {}

	open:push({ id = start_id, f = heuristic(start_id, goal_id, areas) })

	while open.size > 0 do
		local node = open:pop()
		local cur  = node.id

		if cur == goal_id then
			return reconstruct(came_from, goal_id)
		end

		if closed[cur] then goto continue end
		closed[cur] = true

		local area = areas[cur]
		local conns = area.connections
		for i = 1, #conns do
			local nb_id = conns[i]
			if not closed[nb_id] and areas[nb_id] then
				local tentative_g = g_score[cur] + edge_cost(cur, nb_id, areas)
				if not g_score[nb_id] or tentative_g < g_score[nb_id] then
					g_score[nb_id]   = tentative_g
					came_from[nb_id] = cur
					open:push({
						id = nb_id,
						f  = tentative_g + heuristic(nb_id, goal_id, areas),
					})
				end
			end
		end

		::continue::
	end

	return nil -- no path found
end

--- Convert area_id path to world waypoints (bbox centers).
--- @param path   number[]
--- @param areas  NavArea[]
--- @return vec3_t[]
function M.path_to_waypoints(path, areas)
	local wps = {}
	for i = 1, #path do
		local bb = areas[path[i]].bbox
		wps[i] = vec3_t(
			(bb.x_min + bb.x_max) * 0.5,
			(bb.y_min + bb.y_max) * 0.5,
			0 -- TODO: implement z coordinate
		)
	end
	return wps
end

return M
