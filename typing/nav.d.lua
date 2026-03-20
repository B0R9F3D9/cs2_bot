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

---@class NavArea
---@field hull_index integer
---@field dynamic_attribute_flags integer
---@field connections integer[]        # array of neighboring zone IDs
---@field ladders_above integer[]      # usually empty or with few elements
---@field ladders_below integer[]
---@field corners vec3_t[]    				 # array of 4 or 3 corners as vec3_t
---@field bbox AABB
