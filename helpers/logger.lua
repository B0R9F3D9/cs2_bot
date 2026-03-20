---@alias LogLevel 1 | 2 | 3 | 4 | 5

local Logger = {}

local LEVELS = {
	[1] = "[INFO]",
	[2] = "[ERROR]",
	[3] = "[WARNING]",
	[4] = "[SUCCESS]",
	[5] = "[DEBUG]",
}

--- Serialize any value to a readable string
---@param val any
---@param depth? number current recursion depth (default 0)
---@return string
local function serialize(val, depth)
	depth = depth or 0

	local t = type(val)

	if t == "nil" then
		return "nil"
	elseif t == "boolean" or t == "number" then
		return tostring(val)
	elseif t == "string" then
		return val
	elseif t == "function" then
		return "<function>"
	elseif t == "userdata" then
		return "<userdata>"
	elseif t == "thread" then
		return "<thread>"
	elseif t == "table" then
		if depth > 4 then
			return "{...}"
		end

		local parts = {}
		local indent = string.rep("  ", depth + 1)
		local closing = string.rep("  ", depth)

		-- detect array-like table
		local is_array = #val > 0

		if is_array then
			for i, v in ipairs(val) do
				parts[i] = indent .. serialize(v, depth + 1)
			end
		else
			for k, v in pairs(val) do
				local key = type(k) == "string" and k or ("[" .. tostring(k) .. "]")
				table.insert(parts, indent .. key .. " = " .. serialize(v, depth + 1))
			end
		end

		if #parts == 0 then
			return "{}"
		end

		return "{\n" .. table.concat(parts, ",\n") .. "\n" .. closing .. "}"
	end

	return tostring(val)
end

--- Format multiple arguments into a single string
---@param ... any
---@return string
local function format_args(...)
	local parts = {}
	for i = 1, select("#", ...) do
		parts[i] = serialize(select(i, ...))
	end
	return table.concat(parts, " ")
end

--- Get current time as a formatted string with milliseconds
--- @return string
local function get_time()
	local ms = math.floor((os.clock() % 1) * 1000)
	return os.date("%H:%M:%S") .. string.format(".%03d", ms)
end

--- Core log function
---@param level LogLevel
---@param msg string
---@param ... any
local function log(level, msg, ...)
	local prefix = LEVELS[level] or "[INFO]"
	local time = get_time()

	local suffix = ""
	if select("#", ...) > 0 then
		suffix = " " .. format_args(...)
	end

	print(string.format("%s | %-10s| %s%s", time, prefix, msg, suffix))
end

---@param msg string
---@param ... any
function Logger.info(msg, ...) log(1, msg, ...) end

---@param msg string
---@param ... any
function Logger.error(msg, ...) log(2, msg, ...) end

---@param msg string
---@param ... any
function Logger.warn(msg, ...) log(3, msg, ...) end

---@param msg string
---@param ... any
function Logger.success(msg, ...) log(4, msg, ...) end

---@param msg string
---@param ... any
function Logger.debug(msg, ...) log(5, msg, ...) end

return Logger
