local FactionOreUnders = class('FactionOreUnders', cc.Layer)

function FactionOreUnders:create(cityInfo, index)
    local view = FactionOreUnders.new()
    CCLoadSprite:call("loadDynamicResourceByName", "Clash_civi_face")
    utils.getExtendClass( "Template_ui" ):create(view,"FactionOreUnders.ccbi", 0, nil, true)
    if view:initNode(cityInfo, index) then 
        return view 
    end
end

function FactionOreUnders:initNode( cityInfo, index )
    self.m_ctrl = require("game.NewWorld.FactionController").getInstance()
    self.cityInfo = cityInfo
    self.luaMap = cityInfo:call("getLuaMap")
    self.cityIndex = index
    self.m_luaType = cityInfo:getProperty("luaType")

    self:initCity()
    return true
end

function FactionOreUnders:initCity( )
    --从配置中取
    local ore_pic
    if self.m_luaType == WorldCityType.FACTION_CLASH_ORE_ATK then
        ore_pic = "faction_clash_ore_atk.png"
        self.ui.m_lblCityName:setString(getLang('52248140'))
    else
        ore_pic = "faction_clash_ore_def.png"
        self.ui.m_lblCityName:setString(getLang('52248141'))
    end
    local spr = utils.getSafeSprite( ore_pic, "1311.png" )
    if spr then
        spr:setAnchorPoint(ccp(0.5,0.15))
        spr:setScale(0.8)
        self.ui.m_nodeCity:removeAllChildren()
        self.ui.m_nodeCity:addChild(spr)
    end

    -- 修改层级
    local pos = self.cityInfo:call("GetPositionInMap")    
    local labelBatch = WorldMapView:call("getUnBatchLabelNode")
    if labelBatch then
        self.ui.m_nodeOther:retain()
        self.ui.m_nodeOther:removeFromParent()
        labelBatch:addChild(self.ui.m_nodeOther, self.cityIndex)
        local nodePosX,nodePosY = self.ui.m_nodeOther:getPosition()
        self.ui.m_nodeOther:setPosition(pos.x+nodePosX, pos.y+nodePosY)
        self.ui.m_nodeOther:release()
    end 
end

function FactionOreUnders.addFactionOreUnders( index )
	local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
    local dataMap = cityInfo:call("getLuaMap")
	if dataMap == nil then
	    return nil
	end
    local luaType = cityInfo:getProperty("luaType")
    if luaType ~= WorldCityType.FACTION_CLASH_ORE_ATK and luaType ~= WorldCityType.FACTION_CLASH_ORE_DEF then
        return nil
    end
    local pos = cityInfo:call("GetPositionInMap")    
    local ret = CCArray:create()
    local under = FactionOreUnders:create(cityInfo, index)
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    if under.ui.m_nodeOther then
        ret:addObject(under.ui.m_nodeOther)
    end
    world:call("getCityBatchNode"):addChild(under, index)    
    return ret
end

return FactionOreUnders
