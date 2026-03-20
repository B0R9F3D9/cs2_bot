---@class JsonNavArea
---@field area_id integer
---@field hull_index integer
---@field dynamic_attribute_flags integer
---@field corners { x: number, y: number, z: number }[]    # array of 4 or 3 corners, each with x, y, z coordinates
---@field connections integer[]        # array of neighboring zone IDs
---@field ladders_above integer[]      # usually empty or with few elements
---@field ladders_below integer[]

---@alias JsonNavAreas table<string, JsonNavArea>  # keys — strings ("1", "2", ...)

---@class JsonNavData
---@field version integer
---@field sub_version integer
---@field is_analyzed boolean
---@field areas JsonNavAreas


--- @class AABB
--- @field x_min number
--- @field x_max number
--- @field y_min number
--- @field y_max number

--- @class SpatialGrid
--- @field cells        table<number, number[]>  -- flat key -> list of area_ids
--- @field min_x        number
--- @field min_y        number
--- @field cell_size    number

--- @class BakedTriangle
--- @field ax    number  -- vertex A, used as origin for v2 each call
--- @field ay    number
--- @field v0x   number  -- c - a
--- @field v0y   number
--- @field v1x   number  -- b - a
--- @field v1y   number
--- @field d00_w number  -- d11 * inv_denom
--- @field d11_w number  -- d00 * inv_denom
--- @field d01_w number  -- d01 * inv_denom

---@class NavArea
---@field hull_index integer
---@field dynamic_attribute_flags integer
---@field connections integer[]        # array of neighboring zone IDs
---@field ladders_above integer[]      # usually empty or with few elements
---@field ladders_below integer[]
---@field corners vec3_t[]    				 # array of 4 or 3 corners as vec3_t
---@field bbox AABB
---@field baked BakedTriangle[]				 # 1 or 2 triangles baked from corners for fast point-in-area tests
