-- @Author: tangwen
-- @Date:   2019-06-26 10:00:24
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-06-26 20:54:56
local utils = utils

log = {}
utils.log = log

-- log等级
local LOG_VERBOSE   = 0      --详细
local LOG_DEBUG     = 1      --调试
local LOG_INFO      = 2      --信息
local LOG_WARNING   = 3      --警告
local LOG_ERROR     = 4      --错误
local LOG_DISABLE   = 5      --禁止LOG

local MIN_LEVEL = LOG_VERBOSE --LOG_DISABLE
local APP_TYPE_PUBLISH = LUA_DEBUG ~= 1

-- 发布版禁止LOG
if APP_TYPE_PUBLISH then
    MIN_LEVEL = LOG_DISABLE
end



-- tag过滤器
-- 若此变量为nil，不过滤
-- 若此变量不为nil，则只输出tag与它相等的打印
-- 开发时若想屏蔽其它模块的打印，可将它赋值为想看到的打印的tag
local TAG_FILTER = nil

local print = print
local print_ = print
local level_str = {"verbose", "debug", "info", "warning", "error"}
local lua_to_json
local last_output_time
local function output(level, tag, format, ...)

    if APP_TYPE_PUBLISH then
        return
    end

    if level < MIN_LEVEL or (TAG_FILTER ~= nil and tag ~= TAG_FILTER) then return end

    tag = tag or ""
    format = format or ""
    local args = {...}
    for i = 1, table.maxn(args) do    
        if (type(args[i]) == "table") then
            args[i] = lua_to_json(args[i])
        end
    end
    local msg = string.format_custom(format, args[1], args[2], args[3], args[4], args[5], args[6], args[7], args[8])
    local file = debug.getinfo(2, 'S').source
    local line = debug.getinfo(2, 'l').currentline
    local currentTime = utils.timeNow()
    -- cutils.gettime()
    local dt = last_output_time and currentTime - last_output_time or 0
    last_output_time = currentTime
    if APP_TYPE_PUBLISH then
    else
        local str = string.format_custom("[level:%s tag:%s t:%s dt:%s %s:%s] %s\n", level_str[level + 1], tag, currentTime, dt, file, line, msg)
        print_(str)
    end
end

-- tag必须为字符串，一般为类名或代码所在文件名
function log.verbose(tag, format, ...)
    output(LOG_VERBOSE, tag, format, ...)
end

-- tag必须为字符串，一般为类名或代码所在文件名
function log.debug(tag, format, ...)
    output(LOG_DEBUG, tag, format, ...)
end

-- tag必须为字符串，一般为类名或代码所在文件名
function log.info(tag, format, ...)
    output(LOG_INFO, tag, format, ...)
end

-- tag必须为字符串，一般为类名或代码所在文件名
function log.warning(tag, format, ...)
    output(LOG_WARNING, tag, format, ...)
end

-- tag必须为字符串，一般为类名或代码所在文件名
function log.error(tag, format, ...)
    output(LOG_ERROR, tag, format, ...)
end

-- tag必须为字符串，一般为类名或代码所在文件名
-- 若cond为假，则以error类型输出错误信息
function log.assert(cond, tag, format, ...)
    if not cond then
        output(LOG_ERROR, tag or "custom assertion failed!", format, ...)
    end
end

local function _custom_insert( tbl,parm1,parm2 )
    if parm2 then
        table.insert(tbl, "\"")
        table.insert(tbl,parm1)
        table.insert(tbl, "\"")
    else
        table.insert(tbl,parm1)
    end
end

lua_to_json = function(value,value_map)
    value_map = value_map or {}
    local typeName = type(value)
    if typeName == "string" then
        return string.format("\"%s\"", value)
    elseif typeName == "table" then
        if value_map[value] then
            return string.format("\"%s\"","nesting table")
        end

        value_map[value] = true

        local buf = {}

        if table.maxn(value) > 0 then
            table.insert(buf, "[")
            local e_keys = table.keys(value)
            for i,v in ipairs(e_keys) do
                if i ~= 1 then table.insert(buf, ",") end
                _custom_insert(buf, lua_to_json(value[e_keys[i]],value_map))
            end
            table.insert(buf, "]")
        else
            table.insert(buf, "{")
            local flag = false
            for k, v in pairs(value) do
                if flag then
                    table.insert(buf, ",")
                else
                    flag = true
                end
                table.insert(buf, "\"")
                table.insert(buf, tostring(k))
                table.insert(buf, "\":")

                _custom_insert(buf, lua_to_json(v,value_map))
            end
            table.insert(buf, "}")
        end
        return table.concat(buf)
    elseif typeName == "nil" then
        return "null",true
    elseif typeName == "userdata" then
        return "userdata",true
    elseif typeName == "function" then
        return "function",true
    else
        return tostring(value)
    end
    
end

-- 为了使用方便进行重命名
log.v = log.verbose
log.d = log.debug
log.i = log.info
log.w = log.warning
log.e = log.error
log.a = log.assert

utils.lua_to_json = lua_to_json
