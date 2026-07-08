local SuperCampsiteRallyUnderNode = class("SuperCampsiteRallyUnderNode", function (  )
    return cc.Layer:create()
end)


function SuperCampsiteRallyUnderNode:ctor(cityInfo)
    self.luaMap = cityInfo:call("getLuaMap")
    self:refreshView()
end

function SuperCampsiteRallyUnderNode:refreshView()
    local pack, ani = Drequire("game.Battlefield.SuperCampController").getInstance():getCampSkinConfig()
    CCLoadSprite:call("loadDynamicResourceByName", pack)

    local node = AvatarController:getInstance():createNodeByAvatarConfig(ani, -110, -10)
    if not node then
        local spr = CCLoadSprite:createSprite("icon_216006.png")
        spr:setPosition(ccp(0, 90))
        node = cc.Node:create()
        node:addChild(spr)
    end
    self:addChild(node)

end

function AddSuperCampsiteRallyUnderNode( index )

    Dprint("SuperCampsiteRallyUnderNode new")
	local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
    if cityInfo:getProperty("luaType") ~= WorldCityType.SuperCampsiteRally then
        dump(cityInfo:getProperty("luaType"),"hxq cityInfo:getProperty(luaType) is ")
        return nil
    end
    local luaMap = cityInfo:call("getLuaMap")

    local pos = cityInfo:call("GetPositionInMap")    
    local ret = CCArray:create()
    local under = SuperCampsiteRallyUnderNode.new(cityInfo)
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under, index)   
    
    -- 等级
    local spr = utils.getSafeSprite("world_lv_bg.png")
    spr:setPosition(cc.p(-20, -25))
    under:addChild(spr)

    dump(luaMap, "AddSuperCampsiteRallyUnderNode")
    local level = ""
    if luaMap.level then
        level = luaMap.level
    end

    local pos = cityInfo:call("GetPositionInMap")
    local lv = CCLabelBatch:call("create", level, world:call("getLabelNode"))
    if nil ~= lv then
        lv:setScale(0.8);
        -- lv:setSkewY(22.5);
        lv:setColor(cc.c3b(255, 235, 180))
        lv:setPosition(cc.p(pos.x - 20, pos.y - 25))
        ret:addObject(lv)
    end

    local labelName = CCLabelIF:call("create","")
    labelName:call("setString",getLang(luaMap.name or ""))
    labelName:call("setFontSize",20)
    labelName:setAnchorPoint(ccp(0,0.5))
    labelName:setPosition(ccp(10, -25))
    labelName:setColor(cc.c3b(225,174,101))
    under:addChild(labelName)

    -- 最该比率兵种
    local sprRateBg = utils.getSafeSprite("res_btn.png")
    sprRateBg:setPosition(cc.p(0, 250))
    under:addChild(sprRateBg)
    local soldierTbl = Drequire("game.Battlefield.SuperCampController").getInstance():getNpcSoldierTbl(luaMap.npc)
    local rateType = Drequire("game.Battlefield.SuperCampController").getInstance():getMaxRateSoldierType(soldierTbl)
    local sprRate = utils.getSafeSprite(string.format("Icon_army_type%s.png", rateType))
    sprRate:setPosition(cc.p(0, 250))
    sprRate:setScale(0.6)
    under:addChild(sprRate)

    return ret
end

return SuperCampsiteRallyUnderNode