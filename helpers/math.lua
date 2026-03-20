--- Tests if point (px, py) is inside a precomputed triangle.
--- @param px number
--- @param py number
--- @param t  BakedTriangle
--- @return boolean
local function is_inside_baked(px, py, t)
	local v2x = px - t.ax
	local v2y = py - t.ay

	local d20 = v2x * t.v0x + v2y * t.v0y
	local d21 = v2x * t.v1x + v2y * t.v1y

	local v = t.d00_w * d20 - t.d01_w * d21
	if v < -1e-6 then return false end -- early exit

	local w = t.d11_w * d21 - t.d01_w * d20
	if w < -1e-6 then return false end -- early exit

	return (v + w) <= 1.0 + 1e-6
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

--- Precomputes barycentric coefficients for a triangle.
--- Returns nil if the triangle is degenerate (zero area).
--- @param a vec3_t
--- @param b vec3_t
--- @param c vec3_t
--- @return BakedTriangle|nil
local function bake_triangle(a, b, c)
	local v0x = c.x - a.x
	local v0y = c.y - a.y
	local v1x = b.x - a.x
	local v1y = b.y - a.y

	local d00 = v0x * v0x + v0y * v0y
	local d01 = v0x * v1x + v0y * v1y
	local d11 = v1x * v1x + v1y * v1y

	local denom = d00 * d11 - d01 * d01
	if math.abs(denom) < 1e-9 then
		return nil -- degenerate triangle, skip
	end

	local inv = 1.0 / denom

	return {
		ax    = a.x,
		ay    = a.y,
		v0x   = v0x,
		v0y   = v0y,
		v1x   = v1x,
		v1y   = v1y,
		d00_w = d11 * inv,
		d11_w = d00 * inv,
		d01_w = d01 * inv,
	}
end

return {
	is_inside_baked = is_inside_baked,
	calculate_bbox = calculate_bbox,
	bake_triangle = bake_triangle,
}
