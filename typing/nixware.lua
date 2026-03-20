---# nixware typings
---# version 1.1.1

---@meta
--#region: class / enum / alias

---@alias events
---| '"paint"'
---| '"override_view"'
---| '"game_event"'
---| '"console_input"'
---| '"player_chat"'
---| '"string_cmd"'
---| '"unload"'

---@class vec2_t
---@field x number
---@field y number

---@class vec3_t
---@field x number
---@field y number
---@field z number
---@field lerp fun(self: vec3_t, other: vec3_t, fraction: number): vec3_t
---@field length_2d fun(self: vec3_t): number
---@field length fun(self: vec3_t): number
---@field length_2d_sqr fun(self: vec3_t): number
---@field length_sqr fun(self: vec3_t): number
---@field dist_to fun(self: vec3_t, other: vec3_t): number
---@field dist_to_2d fun(self: vec3_t, other: vec3_t): number
---@field dot fun(self: vec3_t, other: vec3_t): number
---@field cross fun(self: vec3_t, other: vec3_t): vec3_t
---@field normalized fun(self: vec3_t): vec3_t
---@field normalize fun(self: vec3_t): number

---@class vec4_t
---@field x number
---@field y number
---@field z number
---@field w number

---@class angle_t
---@field pitch number
---@field yaw number
---@field roll number

---@class color_t
---@field r number
---@field g number
---@field b number
---@field a number
---@field lerp fun(self: color_t, other: color_t, fraction: number): color_t
---@operator call : color_t

---@class base_entity_t
---@field get_abs_origin fun(self: base_entity_t): vec3_t
---@field get_abs_rotation fun(self: base_entity_t): angle_t
---@field get_class_name fun(self: base_entity_t): string
---@field get_entity_handle fun(self: base_entity_t): number
---@field [string] any

---@class convar_t
---@field get_name fun(self: convar_t): string
---@field get_desc fun(self: convar_t): string
---@field get_bool fun(self: convar_t): boolean
---@field get_int fun(self: convar_t): number
---@field get_float fun(self: convar_t): number
---@field get_string fun(self: convar_t): string

---@class game_event_t
---@field get_name fun(self: game_event_t): string
---@field get_int fun(self: game_event_t, key_name: string): number
---@field get_float fun(self: game_event_t, key_name: string): number
---@field get_string fun(self: game_event_t, key_name: string): string
---@field get_pawn fun(self: game_event_t, key_name: string): base_entity_t
---@field get_controller fun(self: game_event_t, key_name: string): base_entity_t
---@field set_int fun(self: game_event_t ,key_name: string, value: number)
---@field set_float fun(self: game_event_t, key_name: string, value: number)
---@field set_string fun(self: game_event_t, key_name: string, value: string)

---@class net_channel_t
---@field get_address fun(self: net_channel_t): string
---@field is_loopback fun(self: net_channel_t): boolean
---@field get_latency fun(self: net_channel_t): number

---@class view_setup_t
---@field fov number
---@field fov_viewmodel number
---@field angles angle_t
---@field origin vec3_t

---@class chat_message_t
---@field is_team_chat fun(self: chat_message_t): boolean
---@field get_entity fun(self: chat_message_t): base_entity_t
---@field get_message_name fun(self: chat_message_t): string
---@field get_name fun(self: chat_message_t): string
---@field get_message fun(self: chat_message_t): string
---@field get_position fun(self: chat_message_t): string
---@field set_message_name fun(self: chat_message_t, message_name: string)
---@field set_name fun(self: chat_message_t, name: string)
---@field set_message fun(self: chat_message_t, message: string)
---@field set_position fun(self: chat_message_t, position: string)

---@class hitbox_t
---@field hitbox_name string
---@field surface_property string
---@field bone_name	string
---@field mins vec3_t
---@field maxs vec3_t
---@field shape_radius number
---@field bone_name_hash number
---@field group_id number
---@field shape_type number
---@field translation_only boolean
---@field crc number
---@field hitbox_index number

---@class trace_filter_t
---@field interacts_with number	Which interaction layers do I interact or collide with? (e.g. I collide with LAYER_INDEX_CONTENTS_PASS_BULLETS because I am not a bullet). NOTE: This is analogous to the solid mask or trace mask in source 1 (bit mask of CONTENTS_ or 1<<LAYER_INDEX_)
---@field interacts_exclude number Which interaction layers do I not interact or collide with? If my exclusion layers match _interacts_as on the other object then no interaction happens.
---@field interacts_as number Which interaction layers do I represent? (e.g. I am a LAYER_INDEX_CONTENTS_PLAYER_CLIP volume). NOTE: This is analogous to contents in source 1 (bit mask of CONTENTS_ or 1<<LAYER_INDEX_)
---@field entity_ids_to_ignore { [1]: number, [2]: number } This is the ID of the game entity which should be ignored
---@field owner_ids_to_ignore { [1]: number, [2]: number }	This is the ID of the owner of the game entity which should be ignored
---@field hierarchy_ids { [1]: number, [2]: number } This is an ID for the hierarchy of game entities (used to disable collision among objects in a hierarchy)
---@field object_set_mask number Set of RnQueryObjectSet bits
---@field collision_group number One of the registered collision groups
---@field hit_solid boolean	If true, then query will hit solid
---@field hit_solid_requires_generate_contacts boolean if true, the FCOLLISION_FUNC_ENABLE_SOLID_CONTACT flag will be checked to hit solid
---@field hit_trigger boolean if true, then query will hit trigger
---@field should_ignore_disabled_pairs boolean If true, then ignores if the query and shape entity IDs are in collision pairs
---@field ignore_if_both_interact_with_hitboxes boolean If true, then ignores if both query and shape interact with LAYER_INDEX_CONTENTS_HITBOX
---@field force_hit_everything boolean If true, will hit any objects without any conditions
---@field unknown boolean Haven't found where this is used yet
---@field iterate_entities boolean If true then calls ShouldHitEntity for each hit entity

---@class rn_collision_attr_t
---@field interacts_as number Which interaction layers do I represent? (e.g. I am a LAYER_INDEX_CONTENTS_PLAYER_CLIP volume). NOTE: This is analogous to contents in source 1 (bit mask of CONTENTS_ or 1<<LAYER_INDEX_)
---@field interacts_with number Which interaction layers do I interact or collide with? (e.g. I collide with LAYER_INDEX_CONTENTS_PASS_BULLETS because I am not a bullet). NOTE: This is analogous to the solid mask or trace mask in source 1 (bit mask of CONTENTS_ or 1<<LAYER_INDEX_)
---@field interacts_exclude number Which interaction layers do I not interact or collide with? If my exclusion layers match _interacts_as on the other object then no interaction happens.
---@field entity_id number This is the ID of the game entity
---@field owner_id number This is the ID of the owner of the game entity
---@field hierarchy_id number This is an ID for the hierarchy of game entities (used to disable collision among objects in a hierarchy)
---@field collision_group number One of the registered collision groups
---@field collision_function_mask number Set of CollisionFunctionMask_t bits

---@class trace_t
---@field hit_entity base_entity_t
---@field hitbox hitbox_t
---@field contents number Contents on other side of surface hit
---@field shape_attributes rn_collision_attr_t	
---@field start_pos vec3_t Start position
---@field end_pos vec3_t Final position
---@field hit_normal vec3_t	Surface normal at impact
---@field hit_point vec3_t	Exact hit point if exact_hit_point is true, otherwise equal to end_pos
---@field hit_offset number	Surface normal hit offset
---@field fraction number Time completed, 1.0 = didn't hit anything
---@field triangle number The index of the triangle that was hit
---@field hitbox_bone_index number The index of the hitbox bone that was hit
---@field ray_type number
---@field start_in_solid boolean If true, the initial point was in a solid area
---@field exact_hit_point boolean If true, then hit_point is the exact hit point of the query and the shape

---@class netvar_t
---@field [string] any

---@class ray_t
---@class texture_t
---@class font_t

--#endregion
--#region: types

vec2_t = {} ---@class vec2_t
vec3_t = {} ---@class vec3_t
vec4_t = {} ---@class vec4_t
angle_t = {} ---@class angle_t
color_t = {} ---@class color_t
base_entity_t = {} ---@class base_entity_t
convar_t = {} ---@class convar_t
game_event_t = {} ---@class game_event_t
net_channel_t = {} ---@class net_channel_t
view_setup_t = {} ---@class view_setup_t
chat_message_t = {} ---@class chat_message_t
hitbox_t = {} ---@class hitbox_t
trace_filter_t = {} ---@class trace_filter_t
rn_collision_attr_t = {} ---@class rn_collision_attr_t
trace_t = {} ---@class trace_t
netvar_t = {} ---@class netvar_t
ray_t = {} ---@class ray_t
texture_t = {} ---@class texture_t
font_t = {} ---@class font_t

---@overload fun(): vec2_t
---@param x number
---@param y number
---@return vec2_t
function vec2_t(x, y) end

---@overload fun(): vec3_t
---@param x number
---@param y number
---@param z number
---@return vec3_t
function vec3_t(x, y, z) end

---@overload fun(): vec4_t
---@param x number
---@param y number
---@param z number
---@param w number
---@return vec4_t
function vec4_t(x, y, z, w) end

---@overload fun(): angle_t
---@overload fun(pitch: number, yaw: number): angle_t
---@param pitch number
---@param yaw number
---@param roll number
---@return angle_t
function angle_t(pitch, yaw, roll) end

---@overload fun(): color_t
---@param r number
---@param g number
---@param b number
---@param a number
---@return color_t
function color_t(r, g, b, a) end

---@return ray_t
---@overload fun(start_offset: vec3_t): ray_t
---@overload fun(start_offset: vec3_t, radius: number): ray_t
---@overload fun(mins: vec3_t, maxs: vec3_t): ray_t
---@overload fun(center_a: vec3_t, center_b: vec3_t, radius: number): ray_t
function ray_t() end

---@param interacts_with number
---@param collision_group number
---@param iterate_entities boolean
---@param should_hit_entity_callback? function
---@return trace_filter_t
function trace_filter_t(interacts_with, collision_group, iterate_entities, should_hit_entity_callback) end

--#endregion
--#region: env

ffi = require 'ffi'

---@class menu
---@field misc_aspect_ratio number
---@field misc_auto_accept boolean
---@field misc_indicators number
---@field misc_removals number
---@field misc_show_player_money boolean
---@field misc_thirdperson boolean
---@field misc_viewmodel_editor boolean
---@field misc_viewmodel_editor_fov number
---@field misc_viewmodel_editor_x number
---@field misc_viewmodel_editor_y number
---@field misc_viewmodel_editor_z number
---@field ragebot_aimbot boolean
---@field ragebot_anti_aim boolean
---@field ragebot_anti_aim_base_yaw_modifier number
---@field ragebot_anti_aim_base_yaw_modifier_offset number
---@field ragebot_anti_aim_base_yaw_offset number
---@field ragebot_anti_aim_pitch number
---@field ragebot_auto_peek boolean
---@field ragebot_auto_peek_retreat_on number
---@field ragebot_auto_strafer boolean
---@field ragebot_auto_strafer_subtick_exploit boolean
---@field ragebot_bunnyhop boolean
---@field ragebot_fov number
---@field ragebot_quick_stop boolean
---@field ragebot_slow_walk boolean
menu = {}

---@overload fun(name: "paint", func: function)
---@overload fun(name: "unload", func: function)
---@overload fun(name: "override_view", func: fun(view_setup: view_setup_t))
---@overload fun(name: "console_input", func: fun(cmd: string))
---@overload fun(name: "player_chat", func: fun(msg: chat_message_t))
---@overload fun(name: "string_cmd", func: fun(cmd: string))
---@overload fun(name: string, func: fun(event: game_event_t))
---@param name string Event name
---@param func function Callback function
function register_callback(name, func) end

---If pattern is not found, return value will be nil
---@param module string Module name to search the pattern in
---@param pattern string IDA style pattern to search for. Wildcard - ?
---@param offset? number Optional. Offset in bytes which will be added to the pointer
---@return userdata?
function find_pattern(module, pattern, offset) end

---If export is not found, return value will be nil
---@param module string
---@param export_name  string
---@return userdata?
function find_export(module, export_name) end

---@return string
function get_user_name() end

---@return string
function get_game_directory() end

---@return string
function get_script_name() end

function unload_script() end

---You can put \0 in the end of the text to prevent newline
---@param text string
---@param color? color_t
function color_print(text, color) end

--#endregion
--#region: math

---@class mathlib
math = {
    ---@param src vec3_t Source vector
    ---@param dst vec3_t 	Destination vector
    ---@return angle_t
    calc_angle = function(src, dst) end,

    ---@param src angle_t
    ---@param dst angle_t
    ---@return number
    calc_fov = function(src, dst) end,

    ---@param angle number
    ---@return number
    normalize_angle = function(angle) end,

    ---@param forward vec3_t
    ---@return angle_t
    vector_angles = function(forward) end,

    ---@param angles angle_t
    ---@return vec3_t forward, vec3_t right, vec3_t up
    angle_vectors = function(angles) end,
}

--#endregion
--#region: cvars

---@type table<string, convar_t>
cvars = setmetatable({}, {
    ---@param name string
    ---@return convar_t?
    __index = function(tbl, name) end
})

--#endregion
--#region: entitylist

entitylist = {
    ---@return base_entity_t
    get_local_player_controller = function() end,

    ---@return base_entity_t
    get_local_player_pawn = function() end,

    ---@param handle number Handle of the entity
    ---@return base_entity_t
    get_entity_from_handle = function(handle) end,

    ---@return netvar_t C_CSGameRules
    get_game_rules = function() end,

    ---@return base_entity_t[]
    ---@overload fun(class_name: string): base_entity_t[]
    ---@overload fun(class_name: string, callback: fun(entity: base_entity_t)): base_entity_t[]
    ---@overload fun(class_name: string, include_inherits: boolean): base_entity_t[]
    ---@overload fun(class_name: string, include_inherits: boolean, callback: fun(entity: base_entity_t)): base_entity_t[]
    get_entities = function() end,
}

--#endregion
--#region: engine

engine = {
    ---@param command string Command to execute
    execute_client_cmd = function(command) end,

    ---@param sound_name string Sound name
    ---@param volume number Volume in the range [0.0, 1.0]
    play_sound = function(sound_name, volume) end,

    ---@param text string Text to print
    chat_print = function(text) end,

    ---@return boolean
    camera_in_thirdperson = function() end,

    ---@return string
    get_level_name = function() end,

    ---@return string
    get_product_version_string = function() end,

    ---@return net_channel_t
    get_net_channel = function() end,

    ---@param pawn base_entity_t Player pawn
    ---@param hitbox_index number Hitbox index
    ---@return hitbox_t
    get_hitbox = function(pawn, hitbox_index) end,

    ---Returns nil if unsuccessful
    ---@param pawn base_entity_t Player pawn
    ---@param hitbox_index number Hitbox index
    ---@return vec3_t? World position of the hitbox
    get_hitbox_pos = function(pawn, hitbox_index) end,

    ---@param module_name string Module name
    ---@param table_name string Name of the table
    ---@param prop_name string Name of the property
    ---@return number
    get_netvar_offset = function(module_name, table_name, prop_name) end,

    ---@param ray ray_t
    ---@param start vec3_t
    ---@param end_pos vec3_t
    ---@param filter trace_filter_t
    ---@return trace_t
    trace_shape = function(ray, start, end_pos, filter) end,

    ---Returns nil if bullet can't hit
    ---@param from_pawn base_entity_t Player whose weapon will be used for this trace
    ---@param from vec3_t Position to start tracing from
    ---@param to vec3_t Position where the trace ends
    ---@return number? damage
    trace_bullet = function(from_pawn, from, to) end,
}

--#endregion
--#region: ui

ui = {
    ---@return boolean
    is_menu_opened = function() end,

    ---@return vec4_t
    get_menu_rect = function() end,
}

--#endregion
--#region: render

render = {
    ---@return vec2_t
    screen_size = function() end,

    ---@return number
    frame_count = function() end,

    ---@return number
    frame_time = function() end,

    ---If you specify a texture that does not exist, return value will be nil.
    ---@param filename string Path to the texture
    ---@return texture_t?
    setup_texture = function(filename) end,

    ---@param buffer number[] Texture buffer. It's an uint32 array which contains RGBA pixels.
    ---@param size vec2_t Texture size
    ---@return texture_t
    setup_texture_rgba = function(buffer, size) end,

    ---@param buffer number[] Texture buffer. It's a byte array which contains image bytes.
    ---@return texture_t
    setup_texture_from_memory = function(buffer) end,

    ---If you specify a font that does not exist, return value will be nil.
    ---@param filename string Path to the font
    ---@param size number Font size
    ---@param flags? number Font flags
    ---@return font_t?
    setup_font = function(filename, size, flags) end,

    ---If you specify a font that does not exist, return value will be nil.
    ---@param text string Text size of which will be calculated
    ---@param font font_t Font object
    ---@param size? number Font size
    ---@return vec2_t?
    calc_text_size = function(text, font, size) end,

    ---If world position is not on the screen, return value will be nil.
    ---@param pos vec3_t World position
    ---@return vec2_t?
    world_to_screen = function(pos) end,

    ---@param texture texture_t Texture object
    ---@param from vec2_t Start position of the texture
    ---@param to vec2_t End position of the texture
    ---@param color? color_t Texture color
    ---@param rounding? number Rounding of the texture
    texture = function(texture, from, to, color, rounding) end,

    ---@param text string Text to render
    ---@param font font_t Font object
    ---@param pos vec2_t Position of where text will be rendered
    ---@param color? color_t Text color
    ---@param size? number Text size
    text = function(text, font, pos, color, size) end,

    ---@param from vec2_t Start position of the line
    ---@param to vec2_t End position of the line
    ---@param color color_t Color of the line
    ---@param thickness? number Thickness of the line
    line = function(from, to, color, thickness) end,

    ---@param from vec2_t Start position of the rectangle
    ---@param to vec2_t End position of the rectangle
    ---@param color color_t Color of the rectangle
    ---@param rounding? number Rounding of the rectangle
    ---@param thickness? number Thickness of the rectangle
    rect = function(from, to, color, rounding, thickness) end,

    ---@param from vec2_t Start position of a rectangle
    ---@param to vec2_t End position of the rectangle
    ---@param color color_t Color of the rectangle
    ---@param rounding? number Rounding of the rectangle
    rect_filled = function(from, to, color, rounding) end,

    ---@param from vec2_t Start position of a rectangle
    ---@param to vec2_t End position of the rectangle
    ---@param col_upr_left color_t Color of the top left corner
    ---@param col_upr_right color_t Color of the top right corner
    ---@param col_bot_right color_t Color of the bottom right corner
    ---@param col_bot_left color_t Color of the bottom left corner
    rect_filled_fade = function(from, to, col_upr_left, col_upr_right, col_bot_right, col_bot_left) end,

    ---@param pos vec2_t Position of the circle
    ---@param radius number Radius of the circle
    ---@param segments number Count of the circle segments
    ---@param color color_t Color of the circle
    ---@param thickness? number Thickness of the circle
    circle = function(pos, radius, segments, color, thickness) end,

    ---@param pos vec2_t Position of the circle
    ---@param radius number Radius of the circle
    ---@param segments number Count of the circle segments
    ---@param color color_t Color of the circle
    circle_filled = function(pos, radius, segments, color) end,

    ---@param pos vec2_t Position of the circle
    ---@param radius number Radius of the circle
    ---@param color_in color_t Color of the center of the circle
    ---@param color_out color_t Color of the edge of the circle
    circle_fade = function(pos, radius, color_in, color_out) end,

    ---@param pos vec2_t Position of the arc
    ---@param radius number Radius of the arc
    ---@param a_min number Start angle of the arc in radians
    ---@param a_max number End angle of the arc in radians
    ---@param segments number Count of the arc segments
    ---@param color color_t Color of the arc
    ---@param thickness? number Thickness of the arc
    arc = function(pos, radius, a_min, a_max, segments, color, thickness) end,

    ---@param points vec2_t[] Array of screen positions
    ---@param color color_t Color of the polygon
    polygon = function(points, color) end,

    ---@param points vec2_t[] Array of screen positions
    ---@param color color_t Color of the polygon
    concave_polygon = function(points, color) end,

    ---@param points vec2_t[] Array of screen positions
    ---@param color color_t Color of the polyline
    ---@param thickness? number Thickness of polyline
    poly_line = function(points, color, thickness) end,

    ---@param from vec2_t Start position of the clip rect
    ---@param to vec2_t End position of the clip rect
    ---@param intersect_with_current_clip_rect? boolean Allow intersections with other clips
    push_clip_rect = function(from, to, intersect_with_current_clip_rect) end,

    pop_clip_rect = function() end,

    ---@param pos vec3_t Position of the circle
    ---@param radius number Radius of the circle
    ---@param color color_t Color of the circle
    ---@param thickness? number Thickness of the circle
    ---@param normal? vec3_t Rotation of the circle
    circle_3d = function(pos, radius, color, thickness, normal) end,

    ---@param pos vec3_t Position of the circle
    ---@param radius number Radius of the circle
    ---@param color color_t Color of the circle
    ---@param normal? vec3_t Rotation of the circle
    circle_filled_3d = function(pos, radius, color, normal) end,

    ---@param pos vec3_t Position of the circle
    ---@param radius number Radius of the circle
    ---@param color_in color_t Color of the center of the circle
    ---@param color_out color_t Color of the edge of the circle
    ---@param normal? vec3_t Rotation of the circle
    circle_fade_3d = function(pos, radius, color_in, color_out, normal) end,
}

--#endregion