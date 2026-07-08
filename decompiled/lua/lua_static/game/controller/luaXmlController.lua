local luaXmlController = class("luaXmlController")

local _instance = nil
-- 使用说明，策划提交的xml表头修改为luaxml_,即可生成lua数据表
-- 获取到的lua表不允许修改，如果需要修改，使用getCloneLuaXml获取一份克隆的表

local function newIndex_limit(inputTable)
    local function __newIndex_limit(tbl)
        local tbl_mt = getmetatable(tbl)
        if not tbl_mt then
            tbl_mt = {
                __newindex = function (t, k, v) error("error write to a read-only table with key = " .. tostring(k)) end,
            }
            setmetatable(tbl, tbl_mt)
        end

        for k, v in pairs(tbl) do
            if type(v) == "table" then
                __newIndex_limit(v)
            end
        end
    end
    __newIndex_limit(inputTable)
    return inputTable
end

local function cloneWithoutMetable(object)
    local lookup_table = {}
    local function _copy(object)
        if type(object) ~= "table" then
            return object
        elseif lookup_table[object] then
            return lookup_table[object]
        end
        local newObject = {}
        lookup_table[object] = newObject
        for key, value in pairs(object) do
            newObject[_copy(key)] = _copy(value)
        end
        return newObject
    end
    return _copy(object)
end

function luaXmlController:ctor()
    -- dump("luaXmlController:updateLuaPath ctor is: ")
    self.xmlIndexTbl = {}
    self.xmlIndexId = nil
    self:updateLuaPath()
end

function luaXmlController:fireEvent(newKey, dict)
	if newKey == "getPropByIdGroup" then
        local group = dict:valueForKey("group"):getCString()
        local propId = dict:valueForKey("propId"):getCString()
        local propParam = dict:valueForKey("propParam"):getCString()
        local value = self:getPropByIdGroup(group, propId, propParam)
        dict:setObject(CCString:create(value), "propValue")
	end
end

function luaXmlController:updateLuaPath(notClear)
    --默认清理
    if not notClear then
        self:clearXMLData()
    end
    local useLocal = LocalController:call("getLocalXmlSign")
    local beGreen = GlobalDataCtr.checkIsGreenServer()
    if beGreen then
        if useLocal then
            self.xmlPath = "localGreen.luaxmlGreen."
        else
            self.xmlPath = "luaxmlGreen."
        end
    else
        if useLocal then
            self.xmlPath = "local.luaxml."
        else
            self.xmlPath = "luaxml."
        end
    end
    -- dump(self.xmlPath, "luaXmlController:updateLuaPath self.xmlPath is: ")
end

function luaXmlController:clearXMLData()
    local oldPath  = self.xmlPath
    if oldPath then
        for key, data in pairs(self.xmlIndexTbl) do
            local path = oldPath .. key
            package.preload[path] = nil
            package.loaded[path] = nil
        end
        local path = oldPath.."luaxml_index"
        package.preload[path] = nil
        package.loaded[path] = nil
    end
    self.xmlIndexTbl = {}
    self.xmlIndexId = nil
end

function luaXmlController:getGroupByKey(groupKey)
    if self.xmlIndexTbl[groupKey] then
        return self.xmlIndexTbl[groupKey]
    end

    if string.find(groupKey, "luaxml_") == nil then
        local dict = LocalController:call("shared"):call("DBXMLManager"):call("getGroupByKey", groupKey) --ccdict*
        local groupDict = dictToLuaTable(dict)

        self.xmlIndexTbl[groupKey] = groupDict

        return groupDict
    end

    local groupDict
    local function requireXml()
        local tbl = require(self.xmlPath..groupKey)
        if tbl then
            groupDict = newIndex_limit(tbl)
            -- groupDict = tbl
        end
    end

    local status = xpcall(requireXml, nil)
    if status then
        -- self.xmlIndexTbl[groupKey] = groupDict
        return groupDict
    else
        return {}
    end
end

function luaXmlController:getCloneLuaXml(tbl)
    return cloneWithoutMetable(tbl)
end

function luaXmlController:getIndexTbl()
    if self.xmlIndexId == nil then
        self.xmlIndexId = require(self.xmlPath.."luaxml_index")
    end
    return self.xmlIndexId
end

function luaXmlController:getPropById(propId, propParam)
    local idIndex = self:getIndexTbl()
    if idIndex[propId] then
        return self:getPropByIdGroup(idIndex[propId], propId, propParam)
    end
    
    return ""
end

function luaXmlController:getPropByIdGroup(group,propId, propParam)
    local groupTbl = self:getGroupByKey(group)
    local tbl = {}
    if groupTbl[propId] then
        tbl = groupTbl[propId]
    end
    return tbl[propParam] or ""
end

function luaXmlController:getPropDictByIdGroup(group,propId)
    local groupTbl = self:getGroupByKey(group)
    if groupTbl and groupTbl[propId] then
        return groupTbl[propId]
    end

    return {}
end


return luaXmlController