-- 巨龙晶矿
local DragonBattleCrystalResourceTitle = class("DragonBattleCrystalResourceTitle", function (  )
    return cc.Layer:create()
end)

function createDBCrystalResourceTitle(cityIndex,luatype)
    CCLoadSprite:call("loadDynamicResourceByName", "dragon_building")
	CCLoadSprite:call("loadDynamicResourceByName", "DragonBattleS13Buff_face")

	local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", cityIndex)
    if nil == cityInfo then
        return nil
    end
    local titleType = luatype == nil and WorldCityType.DRAGON_BATTLE_CRYSTAL_RESOURCE or luatype   
    if cityInfo:getProperty("luaType") ~= titleType then 
		Dprint("createDBCrystalResourceTitle is: ", cityInfo:getProperty("luaType"))    
        return nil
    end

    local luaMap = cityInfo:call("getLuaMap")
    local pic = "dragon_b"..luatype..".png"
    local pos = cityInfo:call("GetPositionInMap") 
    local ret = CCArray:create()

    local under = cc.Node:create()
    local spr    = CCLoadSprite:call("createSprite", pic)
	-- 坐标偏移
	local cfgStr = CCCommonUtilsForLua:getPropByIdGroup("data_config", "dragon_S13", "k4")
    local tmpVec = string.split(cfgStr, "|")
	local iconVec = tmpVec[2] and string.split(tmpVec[2], ",") or {}
	local posyEx = atoi(iconVec[2]) or 0
	local posyEy = atoi(iconVec[3]) or 0
	local s      = atoi(iconVec[1]) or 1
	spr:setScale(       s                    )
    spr:setAnchorPoint( cc.p(0.5 , 0.5)      )
	spr:setPosition(    cc.p(posyEx, posyEy) )
	under:addChild(spr)

    -- bubble
    local bubbleNode = cc.Node:create()
    local btn = cc.ControlButton:create(title, "Helvetica", 18)
	btn:setPreferredSize(cc.size(125, 125))
	btn:setPositionY(51)
	local function onSure()
        local dbCrystalCtrl = require("game.dragonBattle.DragonBattleCrystalController").getInstance()
        dbCrystalCtrl:reqGather(cityIndex)
	end
	btn:addHandleOfControlEvent(onSure, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
    bubbleNode:addChild(btn)
    local sprite = CCLoadSprite:call("createSprite", "but_03.png")
    sprite:setPositionY(51)
    bubbleNode:addChild(sprite)
    local icon = CCLoadSprite:call("createSprite", "db_icon_caiji.png")
    icon:setPositionY(51)
    bubbleNode:addChild(icon)
    bubbleNode:setPositionY(50)
    bubbleNode:setScale(0.8)
    under:addChild(bubbleNode)
    shakeBubble(bubbleNode)

	under:setLocalZOrder(cityIndex)
	under:setPosition(cc.p(pos.x, pos.y))
	under:setTag(cityIndex)
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under, cityIndex)  

    return ret
end

function shakeBubble(shakeNode) 
	shakeNode:stopAllActions()

    local rt0 = cc.RotateTo:create(0.01, 0)
    local rt1 = cc.RotateTo:create(0.1, 15)
    local rt2 = cc.RotateTo:create(0.1, -30)
    local rt3 = cc.RotateTo:create(0.1, 22)
    local rt4 = cc.RotateTo:create(0.1, -14)
    local rt5 = cc.RotateTo:create(0.1, 7)
    local dt = cc.DelayTime:create(5)
    local seq = cc.Sequence:create(rt0, rt1, rt2, rt3, rt4, rt5, dt)
    shakeNode:runAction(cc.RepeatForever:create(seq))
end

return DragonBattleCrystalResourceTitle