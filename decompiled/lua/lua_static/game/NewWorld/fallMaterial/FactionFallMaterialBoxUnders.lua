-- 古迹破碎掉落材料箱
local FactionFallMaterialBoxUnders = class("FactionFallMaterialBoxUnders", function (  )
    return cc.Layer:create()
end)

function addFactionFallMaterialBoxUnders(index,luatype)
	local world = WorldMapView:call("instance")
    if nil == world then
        return nil
    end
    local cityInfo = WorldController:call("getCityInfoByIndex", index)
    if nil == cityInfo then
        return nil
    end
    local titleType = luatype == nil and WorldCityType.CLASH_CIVILIZATION_FALL_MATERIAL or luatype   
    if cityInfo:getProperty("luaType") ~= titleType then 
        dump(cityInfo:getProperty("luaType"),"addFactionFallMaterialBoxUnders is ")       
        return nil
    end
    local ctrl =  require("game.NewWorld.fallMaterial.FactionFallMaterialBoxCtr").getInstance()	
    local luaMap = cityInfo:call("getLuaMap")
    local materialId = luaMap.materialId 
    local materialClashIndex = luaMap.clashIndex or ''
    local cfgData = ctrl:getFallMaterialCfgById(materialId)
    local pic = cfgData and cfgData.pic or ""
    local pos = cityInfo:call("GetPositionInMap")    
    local ret = CCArray:create()

    local under = cc.Node:create()
    local spr = utils.getSafeSprite(pic..".png","ffmb_pic_1.png")
    local scaleNum = atoi(cfgData.restoreType) == 3 and 0.25 or 0.45
    spr:setScale(scaleNum)
    under:addChild(spr) 
    under:setTag(index)
    under:setPosition(cc.p(pos.x, pos.y))
    ret:addObject(under)
    world:call("getCityBatchNode"):addChild(under, index)  

    -- bubble
    local bubbleNode = cc.Node:create()
    local btn = cc.ControlButton:create(title, "Helvetica", 18)
    btn:setPreferredSize(cc.size(120, 120))
    btn:setPositionY(50)
    local function onSure()
        onClickSure(atoi(cfgData.restoreType),index,cityInfo,materialClashIndex)
    end
    btn:addHandleOfControlEvent(onSure, cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
    bubbleNode:addChild(btn)
    local sprite = CCLoadSprite:call("createSprite", "but_03.png")
    sprite:setPositionY(51)
    bubbleNode:addChild(sprite)
    local icon = CCLoadSprite:call("createSprite", "clash_civi_caiji.png")
    icon:setPositionY(51)
    bubbleNode:addChild(icon)
    bubbleNode:setPositionY(45)
    bubbleNode:setScale(0.8)
    under:addChild(bubbleNode)
    shakeBubble(bubbleNode)
    
    -- 添加文本
    local labelBatch = WorldMapView:call("getUnBatchLabelNode")
    if labelBatch and cfgData then
        local nameBgPic = "name_bg.png" 
        local nameBg = CCLoadSprite:call("createSprite", nameBgPic)
        nameBg:setPosition(cc.p(0, -55))
        nameBg:setScaleX(1.2)
        under:addChild(nameBg)
         
        local nameStr = getLang(cfgData.name)
        local nameLabel = cc.Label:createWithSystemFont(nameStr, "Helvetica", 18, cc.size(0.0,0))
        nameLabel:setColor(cc.c3b(242, 237, 222))
        nameLabel:setAnchorPoint(cc.p(0.5, 0.5))
        labelBatch:addChild(nameLabel, index)
        nameLabel:setPosition(pos.x, pos.y - 55)
        ret:addObject(nameLabel)
    end 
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

local ctrl =  require("game.NewWorld.fallMaterial.FactionFallMaterialBoxCtr").getInstance()	
function onClickSure(restoreType,cityIndex,m_cityInfo,materialClashIndex)
    if restoreType == ctrl.RestoreType.Medicament then
        local function callbackFun( tbl )
            local data = dictToLuaTable(dict)
            local collectPotionMax = tbl and tonumber(tbl.collectPotionMax) or 0
            local collectPotion = tbl and tonumber(tbl.collectPotion) or 0
            onAttackButton(cityIndex,restoreType,materialClashIndex,collectPotion,collectPotionMax)
        end 
        local WorldDetailCommand = Drequire("game.command.WorldDetailCommand")
        local cmd = WorldDetailCommand:create(cityIndex, m_cityInfo:getProperty("tileServerId"),callbackFun)
        cmd:send()
    else
        onAttackButton(cityIndex,restoreType,materialClashIndex)
    end
end

function onAttackButton(cityIndex,materialType,materialClashIndex,collectPotion,collectPotionMax)
    local matchType = MarchMethodType.CLASH_CIVILIZATION_GAIN_FALL
    local function checkCanAttack(materialType,collectPotion,collectPotionMax)
        local state = true
        if materialType == ctrl.RestoreType.Medicament then
            state = collectPotion < collectPotionMax
        end
        return state
    end

    if not checkCanAttack(materialType,collectPotion,collectPotionMax) then
        CCCommonUtilsForLua:call('flyHint', '', '', getLang('52661606'))
        return
    end
    local marchInfo = WorldController:call("getInstance"):getProperty("m_marchInfo")  
    for k, v in pairs(marchInfo) do       
        if v:getProperty("ownerType") == PlayerType.PlayerSelf  and  v:getProperty("marchType") == matchType then                 
            CCCommonUtilsForLua:call('flyHint', '', '', getLang('670706'))
            return
        end        
    end
    
    local function doGoBox(  )
        ctrl:reqMaterialBoxCmd(cityIndex, matchType)
    end
    local warningTips = ToolController:call("getBeforeBattleWarning")
    if warningTips ~= "" then
        if not ctrl:checkFallMaterialGet(materialClashIndex) then
            doGoBox()
        else
            YesNoDialog:call("show", warningTips, cc.CallFunc:create(doGoBox))
        end
    else
        doGoBox()
    end
end

return FactionFallMaterialBoxUnders