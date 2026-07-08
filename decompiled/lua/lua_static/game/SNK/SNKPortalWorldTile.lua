local SNKPortalWorldTile = class("SNKPortalWorldTile",function()
    return NewBaseTileLuaInfo:call("create")
end
)

function SNKPortalWorldTile.create( index )
    local ret = SNKPortalWorldTile.new()
    if ret:initView(index) == false then
        ret = nil
    end
    return ret
end

function SNKPortalWorldTile:initView( index )
    Dprint("@@ SNKPortalWorldTile:initView".. tostring(index))
    self.cityIndex = index
    self:call("setCityIndex", index)

    if self:call("initTile", true) == false then
        return false
    end

    local cityInfo = self:call("getCityInfo")
    Dprint("cityInfo", cityInfo)
    if nil == cityInfo then
        return false
    end
    self.m_cityInfo = cityInfo

    local luaMap = cityInfo:call("getLuaMap")
    dump(luaMap)
    self.m_luaMap = luaMap
    self.dataBack = false
    self:initNodeEvent()
    self:call("addToParent")
    self:refreshView()
    Dprint("SNKPortalWorldTile:initView finish")
    return true
end