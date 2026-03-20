-- Barycentric coordinates — is a point inside a triangle?
-- Returns true and barycentric weights if inside (including boundaries).
--- @param p vec3_t point to test
--- @param a vec3_t triangle vertex A
--- @param b vec3_t triangle vertex B
--- @param c vec3_t triangle vertex C
--- @return boolean is_inside whether the point lies inside the triangle
local function is_inside_triangle_3d(p, a, b, c)
	local v0 = c - a
	local v1 = b - a
	local v2 = p - a

	local d00 = v0:dot(v0)
	local d01 = v0:dot(v1)
	local d11 = v1:dot(v1)
	local d20 = v2:dot(v0)
	local d21 = v2:dot(v1)

	local denom = d00 * d11 - d01 * d01
	if math.abs(denom) < 1e-9 then return false end

	-- TODO: test early exit
	local inv_denom = 1.0 / denom
	local v = (d11 * d20 - d01 * d21) * inv_denom
	local w = (d00 * d21 - d01 * d20) * inv_denom
	local u = 1.0 - v - w

	return (u >= -1e-6 and v >= -1e-6 and w >= -1e-6)
end


-- Barycentric coordinates — is a point inside a triangle? (ONLY 2D X-Y plane, ignores Z)
-- Returns true and barycentric weights if inside (including boundaries).
--- @param p vec3_t point to test
--- @param a vec3_t triangle vertex A
--- @param b vec3_t triangle vertex B
--- @param c vec3_t triangle vertex C
--- @return boolean is_inside whether the point lies inside the triangle
local function is_inside_triangle_2d(p, a, b, c)
	local v0x, v0y = c.x - a.x, c.y - a.y
	local v1x, v1y = b.x - a.x, b.y - a.y
	local v2x, v2y = p.x - a.x, p.y - a.y

	local d00 = v0x * v0x + v0y * v0y
	local d01 = v0x * v1x + v0y * v1y
	local d11 = v1x * v1x + v1y * v1y
	local d20 = v2x * v0x + v2y * v0y
	local d21 = v2x * v1x + v2y * v1y

	local denom = d00 * d11 - d01 * d01
	if math.abs(denom) < 1e-9 then return false end

	-- TODO: test early exit
	local inv_denom = 1.0 / denom
	local v = (d11 * d20 - d01 * d21) * inv_denom
	local w = (d00 * d21 - d01 * d20) * inv_denom
	local u = 1.0 - v - w

	return (u >= -1e-6 and v >= -1e-6 and w >= -1e-6)
end

--- Calculates an axis-aligned bounding box AABB (ONLY X-Y plane)
--- @param corners vec3_t[]
--- @return AABB
local function calculate_bbox(corners)
	local x_min = corners[1].x
	local x_max = corners[1].x
	local y_min = corners[1].y
	local y_max = corners[1].y

	-- start from 2 — corner[1] is already the baseline above
	for i = 2, #corners do
		local c = corners[i]
		if c.x < x_min then x_min = c.x end
		if c.x > x_max then x_max = c.x end
		if c.y < y_min then y_min = c.y end
		if c.y > y_max then y_max = c.y end
	end

	return { x_min = x_min, x_max = x_max, y_min = y_min, y_max = y_max }
end

return {
	is_inside_triangle = is_inside_triangle_2d,
	calculate_bbox = calculate_bbox,
}
