--- A lightweight JSON encode/decode library for Lua.
---@module json
---@author 0cgu

local json = {     
  _VERSION = "json 1.0 stable",
  _AUTHOR = "0cgu", 
}

--- JSON null representation.
-- Acts like a unique null value.
json.null = setmetatable({}, { __tostring = function() return "null" end })

--- Enable debug logging for internal operations.
json.debug = false

-------------------------------------------------------------------------------
-- Internal utilities
-------------------------------------------------------------------------------

--- Number of characters of context shown around error position.
json.error_context_len = 20

--- Prints debug messages if json.debug is true.
-- @param fmt (string) Format string.
-- @param ... (vararg) Arguments for format string.
local function log_debug(fmt, ...)
  if json.debug then print(('[DEBUG] ' .. fmt):format(...)) end
end

--- Throws a JSON error with optional context around the error position.
-- @param msg (string) Error message.
-- @param str (string) Input string being parsed or encoded.
-- @param pos (number) Position in string where error occurred.
local function throw_error(msg, str, pos)
  local snippet = ""
  if str and pos then
    local a = math.max(1, pos - json.error_context_len)
    local b = math.min(#str, pos + json.error_context_len)
    snippet = string.format(" (context: %q)", str:sub(a, b))
  end
  error(('[JSON ERROR] %s at pos %s%s'):format(msg, pos or "?", snippet), 2)
end

--- Merges user options with default options.
-- Only known keys are overridden.
-- @param opts (table|nil) User-provided options.
-- @return (table) Merged options.
local function merge_opts(opts)
  local D = {
    pretty = false,        -- Format JSON with indentation and newlines.
    indent = "  ",         -- Indentation string (e.g., two spaces).
    sort_keys = false,     -- Sort object keys lexicographically.
    allow_sparse = false,  -- Allow sparse arrays (missing numeric keys).
    max_depth = 128,       -- Maximum allowed nested depth.
  }
  if not opts then return D end
  for k, v in pairs(opts) do
    if D[k] ~= nil then D[k] = v end
  end
  return D
end

-------------------------------------------------------------------------------
-- Encoding functions
-------------------------------------------------------------------------------

local encode_dispatch

--- Map of special characters to their escaped JSON sequences.
local escape_map = {
  ['"']  = '\\"',
  ['\\'] = '\\\\',
  ['\b'] = '\\b',
  ['\f'] = '\\f',
  ['\n'] = '\\n',
  ['\r'] = '\\r',
  ['\t'] = '\\t',
}

--- Encodes a Lua string to a JSON string literal, escaping special characters.
-- @param s (string) Input string.
-- @return (string) JSON string literal with quotes.
local function encode_string(s)
  -- Replace control characters and special characters by escape sequences or unicode.
  return '"' .. s:gsub('[%z\1-\31\\"]', function(c)
    return escape_map[c] or string.format("\\u%04X", c:byte())
  end) .. '"'
end

--- Encodes a Lua number to JSON number representation.
-- Throws error for NaN or infinite values.
-- @param n (number) Input number.
-- @return (string) JSON number as string.
local function encode_number(n)
  if n ~= n or n == math.huge or n == -math.huge then
    throw_error("invalid number: " .. tostring(n))
  end
  -- Use %.17g for maximum precision without trailing zeros.
  return string.format("%.17g", n)
end

--- Encodes a Lua boolean to JSON "true" or "false".
-- @param b (boolean) Input boolean.
-- @return (string) "true" or "false".
local function encode_boolean(b)
  return b and "true" or "false"
end

--- Encodes Lua nil or json.null to JSON "null".
-- @return (string) "null"
local function encode_nil()
  return "null"
end

--- Encodes a Lua table to JSON array or object.
-- Detects array vs object.
-- Checks for circular references and max depth.
-- @param tbl (table) Table to encode.
-- @param opts (table) Options table.
-- @param depth (number) Current recursion depth.
-- @param stack (table) Table of visited tables to detect cycles.
-- @return (string) JSON encoded table.
local function encode_table(tbl, opts, depth, stack)
  log_debug("encode_table depth=%d", depth)
  if depth > opts.max_depth then throw_error("max depth exceeded") end
  if stack[tbl] then throw_error("circular reference detected") end
  stack[tbl] = true

  -- Determine if table is an array (numeric contiguous keys) or object (string keys).
  local is_array, max_i, count = true, 0, 0
  for k in pairs(tbl) do
    if type(k) ~= "number" or k <= 0 or k ~= math.floor(k) then
      is_array = false
      break
    end
    max_i = math.max(max_i, k)
    count = count + 1
  end

  -- If array, check for sparse keys unless allowed by option.
  if is_array and not opts.allow_sparse then
    for i = 1, max_i do
      if tbl[i] == nil then throw_error("sparse array not allowed") end
    end
  end

  local parts = {}
  local indent_cur = opts.pretty and string.rep(opts.indent, depth) or ""
  local indent_nxt = opts.pretty and string.rep(opts.indent, depth + 1) or ""
  local nl, sep = opts.pretty and "\n" or "", opts.pretty and " " or ""

  if is_array then
    -- Encode JSON array
    parts[#parts+1] = "[" .. nl
    for i = 1, max_i do
      parts[#parts+1] = indent_nxt .. encode_dispatch(tbl[i], opts, depth + 1, stack)
      if i < max_i then parts[#parts+1] = "," .. nl end
    end
    parts[#parts+1] = nl .. indent_cur .. "]"
  else
    -- Encode JSON object
    parts[#parts+1] = "{" .. nl
    local keys = {}
    for k in pairs(tbl) do
      if type(k) ~= "string" then
        throw_error("object keys must be strings")
      end
      keys[#keys+1] = k
    end
    if opts.sort_keys then
      table.sort(keys)
    end
    for i, k in ipairs(keys) do
      parts[#parts+1] = indent_nxt .. encode_string(k) .. ":" .. sep .. encode_dispatch(tbl[k], opts, depth + 1, stack)
      if i < #keys then parts[#parts+1] = "," .. nl end
    end
    parts[#parts+1] = nl .. indent_cur .. "}"
  end

  stack[tbl] = nil
  return table.concat(parts)
end

--- Dispatches encoding based on Lua value type.
-- Handles json.null, nil, boolean, number, string, table, and __tojson metamethod.
-- @param v (any) Value to encode.
-- @param opts (table) Options table.
-- @param depth (number) Current recursion depth.
-- @param stack (table) Table of visited tables.
-- @return (string) JSON encoded value.
encode_dispatch = function(v, opts, depth, stack)
  if v == json.null then return encode_nil() end
  local t = type(v)
  if t == "nil" then
    return encode_nil()
  elseif t == "boolean" then
    return encode_boolean(v)
  elseif t == "number" then
    return encode_number(v)
  elseif t == "string" then
    return encode_string(v)
  elseif t == "table" then
    local mt = getmetatable(v)
    -- Custom encoding via __tojson metamethod, must return a JSON string.
    if mt and type(mt.__tojson) == "function" then
      local res = mt.__tojson(v)
      if type(res) ~= "string" then
        throw_error("__tojson metamethod must return a string")
      end
      return res
    end
    return encode_table(v, opts, depth, stack)
  else
    throw_error("unsupported type: " .. t)
  end
end

--- Encodes a Lua value into JSON string.
-- @param v (any) Value to encode.
-- @param opts (table|nil) Optional encoding options.
-- @return (string) JSON string.
function json.encode(v, opts)
  return encode_dispatch(v, merge_opts(opts), 0, {})
end

--- Safely encodes a Lua value into JSON string, catching errors.
-- @param v (any) Value to encode.
-- @param opts (table|nil) Optional encoding options.
-- @return (string|nil) JSON string if successful, or nil on error.
-- @return (nil|string) Error message if encoding failed, or nil if successful.
function json.encodeSafe(v, opts)
  local ok, res = pcall(json.encode, v, opts)
  return ok and res or nil, ok and nil or res
end

-------------------------------------------------------------------------------
-- Decoding functions
-------------------------------------------------------------------------------

--- Skips whitespace characters starting from position i.
-- @param s (string) Input JSON string.
-- @param i (number) Starting position.
-- @return (number) Position of first non-whitespace character.
local function skip_ws(s, i)
  while i <= #s and s:sub(i, i):match("[%s\n\r\t]") do
    i = i + 1
  end
  return i
end

--- Decodes a \uXXXX Unicode escape sequence to UTF-8 character.
-- Handles surrogate pairs for supplementary characters.
-- @param s (string) Input JSON string.
-- @param i (number) Position after "\u".
-- @return (string) UTF-8 character.
-- @return (number) New position after processing.
local function decode_unicode_escape(s, i)
  local hex = s:sub(i, i + 3)
  if not hex:match("%x%x%x%x") then
    throw_error("invalid unicode escape", s, i - 2)
  end
  local cp = tonumber(hex, 16)
  i = i + 4
  -- Check for high surrogate and low surrogate pair for UTF-16.
  if cp >= 0xD800 and cp <= 0xDBFF and s:sub(i, i + 1) == "\\u" then
    local low = tonumber(s:sub(i + 2, i + 5), 16)
    if not low or low < 0xDC00 or low > 0xDFFF then
      throw_error("invalid low surrogate", s, i)
    end
    cp = 0x10000 + ((cp - 0xD800) * 0x400) + (low - 0xDC00)
    i = i + 6
  end
  return utf8.char(cp), i
end

local MAX_PARSE_DEPTH = 512
local parse_depth = 0

--- Parses a JSON value recursively from a string at position i.
-- Supports string, number, object, array, true, false, null.
-- @param s (string) Input JSON string.
-- @param i (number) Current parse position.
-- @return (any) Parsed Lua value.
-- @return (number) Position after parsing the value.
function json._parse_value(s, i)
  if parse_depth > MAX_PARSE_DEPTH then throw_error("exceeded max parse depth", s, i) end
  parse_depth = parse_depth + 1

  i = skip_ws(s, i)
  local c = s:sub(i, i)
  if c == '"' then
    -- Parse JSON string literal.
    local b, j, out = {}, i + 1, i + 1
    while j <= #s do
      local ch = s:sub(j, j)
      if ch == '"' then
        b[#b + 1] = s:sub(out, j - 1)
        parse_depth = parse_depth - 1
        return table.concat(b), j + 1
      elseif ch == '\\' then
        b[#b + 1] = s:sub(out, j - 1)
        local esc = s:sub(j + 1, j + 1)
        if esc == 'u' then
          local uc
          uc, j = decode_unicode_escape(s, j + 2)
          b[#b + 1] = uc
          out = j
        else
          local m = {
            ['"'] = '"', ['/'] = '/', ['\\'] = '\\',
            b = '\b', f = '\f', n = '\n', r = '\r', t = '\t'
          }
          if not m[esc] then throw_error("invalid escape", s, j) end
          b[#b + 1] = m[esc]
          j = j + 2
          out = j
        end
      else
        j = j + 1
      end
    end
    throw_error("unterminated string", s, i)
  elseif c == "{" then
    -- Parse JSON object
    local obj, j = {}, skip_ws(s, i + 1)
    if s:sub(j, j) == "}" then
      parse_depth = parse_depth - 1
      return obj, j + 1
    end
    while true do
      if s:sub(j, j) ~= '"' then throw_error("expected string for object key", s, j) end
      local key
      key, j = json._parse_value(s, j)
      j = skip_ws(s, j)
      if s:sub(j, j) ~= ':' then throw_error("expected ':'", s, j) end
      j = skip_ws(s, j + 1)
      local val
      val, j = json._parse_value(s, j)
      obj[key] = val
      j = skip_ws(s, j)
      local sep = s:sub(j, j)
      if sep == "}" then
        parse_depth = parse_depth - 1
        return obj, j + 1
      elseif sep == "," then
        if s:sub(j + 1, j + 1) == "}" then throw_error("trailing comma in object", s, j) end
        j = skip_ws(s, j + 1)
      else
        throw_error("expected ',' or '}'", s, j)
      end
    end
  elseif c == "[" then
    -- Parse JSON array
    local arr, j, idx = {}, skip_ws(s, i + 1), 1
    if s:sub(j, j) == "]" then
      parse_depth = parse_depth - 1
      return arr, j + 1
    end
    while true do
      local val
      val, j = json._parse_value(s, j)
      arr[idx], idx = val, idx + 1
      j = skip_ws(s, j)
      local sep = s:sub(j, j)
      if sep == "]" then
        parse_depth = parse_depth - 1
        return arr, j + 1
      elseif sep == "," then
        if s:sub(j + 1, j + 1) == "]" then throw_error("trailing comma in array", s, j) end
        j = skip_ws(s, j + 1)
      else
        throw_error("expected ',' or ']'", s, j)
      end
    end
  elseif s:sub(i, i + 3) == "true" then
    parse_depth = parse_depth - 1
    return true, i + 4
  elseif s:sub(i, i + 4) == "false" then
    parse_depth = parse_depth - 1
    return false, i + 5
  elseif s:sub(i, i + 3) == "null" then
    parse_depth = parse_depth - 1
    return nil, i + 4
  else
    -- Parse number using pattern.
    local pat = "^-?%d+%.?%d*[eE]?[+-]?%d*"
    local num = s:match(pat, i)
    if num and tonumber(num) then
      parse_depth = parse_depth - 1
      return tonumber(num), i + #num
    end
    throw_error("unexpected token", s, i)
  end
end

--- Parses a JSON string to Lua value.
-- Throws error on malformed JSON.
-- @param s (string) JSON string.
-- @return (any) Parsed Lua value.
function json.decode(s)
  parse_depth = 0
  local val, pos = json._parse_value(s, 1)
  pos = skip_ws(s, pos)
  if pos <= #s then
    throw_error("trailing garbage", s, pos)
  end
  return val
end

--- Safely parses a JSON string to Lua value, catching errors.
-- @param s (string) JSON string.
-- @return (any|nil) Parsed Lua value, or nil if parse failed.
-- @return (nil|string) Error message if parse failed, or nil if successful.
function json.decodeSafe(s)
  local ok, res = pcall(json.decode, s)
  return ok and res or nil, ok and nil or res
end

return json