local DragonLvUpPopView = class("DragonLvUpPopView", function() return PopupBaseView:call("create") end)
DragonLvUpPopView.__index = DragonLvUpPopView

-------------------  DragonImmediatelyLevelUpCmd START   -----------------------
DragonImmediatelyLevelUpCmd = class("DragonImmediatelyLevelUpCmd", LuaCommandBase) -- 一键升级协议
function DragonImmediatelyLevelUpCmd.create(uuid, type)
    MyPrint("DragonImmediatelyLevelUpCmd.create", uuid, type)
    local ret = DragonImmediatelyLevelUpCmd.new()
    ret:initWithName("petdragon.immediately.level.up")
    ret:putParam("petDragonUid", CCString:create(uuid))
    ret:putParam("eatExpType", CCInteger:create(type)) -- 0：金币；1：资源
    return ret
end

function DragonImmediatelyLevelUpCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    Dprint("DragonImmediatelyLevelUpCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    if params:objectForKey("userResource") then
        local userResource = params:objectForKey("userResource")
        if userResource:objectForKey("gold") then
            local gold = tonumber(userResource:valueForKey("gold"):getCString())
            UIComponent:call("updateGold", gold)
        end
        local resourceInfo = GlobalData:call("shared"):getProperty("resourceInfo")
        if resourceInfo then
            resourceInfo:call("setResourceData", userResource)
        end
    end
        
    DragonController:call("getInstance"):call("synchronizeDragonData", params)
    CCSafeNotificationCenter:postNotification("DragonLvUpView_refresh", params)
    return true
end
-------------------  DragonImmediatelyLevelUpCmd END   -----------------------


function DragonLvUpPopView:create(uuid)
	local ret = DragonLvUpPopView.new()
    Drequire("game.NewDragon.DragonLvUpPopView_ui"):create(ret, 1)
    if ret:initView(uuid) == false then
        return nil
    end
    return ret
end

function DragonLvUpPopView:initView( uuid )
	self.m_uuid = uuid
    self.m_type = -1 -- 0：金币；1：资源；-1: 未选择
    self.ui.m_yesSprite1:setVisible(false)
    self.ui.m_yesSprite2:setVisible(false)
    self.ui.m_upgradeBtn:setEnabled(false)
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)
end

function DragonLvUpPopView:refreshView()
    local frame = CCLoadSprite:call('getSF', 'normal_btn.png')
    if frame then
        self.ui.m_upgradeBtn:setBackgroundSpriteFrameForState(frame, CCControlStateNormal)
        self.ui.m_upgradeBtn:setBackgroundSpriteFrameForState(frame, CCControlStateHighlighted)
    end
    frame = CCLoadSprite:call('getSF', 'disable_btn.png')
    if frame then 
        self.ui.m_upgradeBtn:setBackgroundSpriteFrameForState(frame, CCControlStateDisabled)
    end
	local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
	if dragonInfo == nil then
        return
    end

    local name = CCCommonUtilsForLua:call("getNameById", dragonInfo:call("getBaseId"))
    self.ui.m_nameLabel:setString(name)
    self:setResCostInfo()
    self:setStoneCostInfo()
    self:setTipsLabel()
end

function DragonLvUpPopView:onClickUpgrade(  )
    if self.m_type ~= -1 then
        local cmd = DragonImmediatelyLevelUpCmd.create(self.m_uuid, self.m_type)
        cmd:send()
        PopupViewController:call("removePopupView", self)
    else
        MyPrint("DragonLvUpPopView:onClickUpgrade. didn't select type!!") -- 未选择类型
        -- self.ui.m_upgradeBtn:setEnabled(false)
    end
end

function DragonLvUpPopView:setResCostInfo(  )
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end
    local itemId = dragonInfo:call("getItemId")
    self.m_type = -1
    self.resourceType = WorldResourceType.Wood
    self.resourceCost = 0
    local resCost = CCCommonUtilsForLua:call("getPropById", itemId, "exp_resource")
    local resTbl = string.split(resCost, ";")
    local needGoldAll = 0
    local needResAll = 0
    self.ui.m_selectFrame1:setVisible(true)
    self.ui.m_unableSelectFrame1:setVisible(false)
    self.ui.m_selectFrame2:setVisible(true)
    self.ui.m_unableSelectFrame2:setVisible(false)
    if #resTbl == 2 then
        self.resourceType = tonumber(resTbl[1])
        self.resourceCost = tonumber(resTbl[2])
    end
    local levelUpResMinus = 0
    local oldResourceCost = self.resourceCost
    if self.resourceType == 0 then 
        levelUpResMinus = DragonEffectNum.LevelUpWoodMinus
        self.ui.m_resNameLabel:setString(getLang("150827"))
    elseif self.resourceType == 3 then 
        levelUpResMinus = DragonEffectNum.LevelUpFoodMinus
        self.ui.m_resNameLabel:setString(getLang("150826"))
    elseif self.resourceType == 2 then 
        levelUpResMinus = DragonEffectNum.LevelUpIronMinus
        self.ui.m_resNameLabel:setString(getLang("150828"))
    elseif self.resourceType == 1 then 
        levelUpResMinus = DragonEffectNum.LevelUpStoneMinus
        self.ui.m_resNameLabel:setString(getLang("150829"))
    end
    self.resourceCost = self.resourceCost * (1 - CCCommonUtilsForLua:call("getEffectValueByNum", levelUpResMinus) / 100)
    self.expAddOnce = tonumber(CCCommonUtilsForLua:call("getPropById", itemId, "exp_once")) -- 点击一次所加经验
    self.goldCost = tonumber(CCCommonUtilsForLua:call("getPropById", itemId, "exp_gold")) * (1 - CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.LevelUpGoldMinus) / 100)

    local pic = CCCommonUtilsForLua:call("getResourceIconByType", self.resourceType)
    local spr = CCLoadSprite:call("createSprite", pic)
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 50, true)
    self.ui.m_resIconNode:removeAllChildren()
    self.ui.m_resIconNode:addChild(spr)
    local nowHave = 0
    if self.resourceType == WorldResourceType.Wood then
        nowHave = GlobalData:call("shared"):getProperty("resourceInfo"):call("totalWood")
    elseif self.resourceType == WorldResourceType.Food then
        nowHave = GlobalData:call("shared"):getProperty("resourceInfo"):call("totalFood")
    elseif self.resourceType == WorldResourceType.Iron then
        nowHave = GlobalData:call("shared"):getProperty("resourceInfo"):call("totalIron")
    elseif self.resourceType == WorldResourceType.Stone then
        nowHave = GlobalData:call("shared"):getProperty("resourceInfo"):call("totalStone")
    end

    local totalExp = tonumber(CCCommonUtilsForLua:call("getPropById", itemId, "exp"))
    local nowExp = dragonInfo:call("getExp")
    local needCount = 0 -- 
    if nowExp >= totalExp then
        needCount = 0
    else
        needCount = math.ceil((totalExp - nowExp) / self.expAddOnce)
    end

    self.ui.m_resNumLabel:setString( CC_ITOA_K(self.resourceCost*needCount).."/"..CC_ITOA_K(nowHave) )
    self.ui.m_goldNumLabel:setString( CC_ITOA_K(self.goldCost*needCount).."/"..CC_ITOA_K(GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold")))
    if self.resourceCost*needCount > nowHave then 
        self.ui.m_resNumLabel:setColor(cc.c3b(150, 58, 58))
        self.ui.m_selectFrame1:setVisible(false)
        self.ui.m_unableSelectFrame1:setVisible(true)
    else
        self.m_type = 1
        -- self.ui.m_upgradeBtn:setEnabled(true)
    end
    if self.goldCost*needCount > GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold") then 
        self.ui.m_goldNumLabel:setColor(cc.c3b(150, 58, 58))
        self.ui.m_selectFrame2:setVisible(false)
        self.ui.m_unableSelectFrame2:setVisible(true)
    else
        if self.m_type == -1 then 
            self.m_type = 0
        end
    end
    if self.m_type == -1 then 
        self.ui.m_upgradeBtn:setEnabled(false)
    elseif self.m_type == 0 then 
        self.ui.m_upgradeBtn:setEnabled(true)
        self.ui.m_yesSprite1:setVisible(false)
        self.ui.m_yesSprite2:setVisible(true)
    elseif self.m_type == 1 then 
        self.ui.m_upgradeBtn:setEnabled(true)
        self.ui.m_yesSprite1:setVisible(true)
        self.ui.m_yesSprite2:setVisible(false)
    end
end

function DragonLvUpPopView:setStoneCostInfo(  )
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end

    local data = {}
    local itemCost = CCCommonUtilsForLua:call("getPropById", dragonInfo:call("getItemId"), "level_item")
    local itemTbl = string.split(itemCost, "|")
    self.itemEnough = true

    for i=1,#itemTbl do
        local itemStr = itemTbl[i]
        local item = string.split(itemStr, ";")
        if #item == 2 then
            local toolInfo = ToolController:call("getToolInfoByIdForLua", tonumber(item[1]))
            if toolInfo == nil then
                self.itemEnough = false
            else
                local needValue = tonumber(item[2])
                local effectNum = CCCommonUtilsForLua:call("getEffectValueByNum", 2381)
                if effectNum > 0 then
                    needValue = math.floor(needValue * (100 - effectNum)/100)
                end
                if toolInfo:call("getCNT") < needValue then
                    self.itemEnough = false
                end
            end
            data[#data + 1] = { uuid = self.m_uuid, itemType = 1, itemId = tonumber(item[1]), value = tonumber(item[2])}
        end
    end
    dump(data, "DragonLvUpPopView:setCostInfo")
    local toolInfo = ToolController:call("getToolInfoByIdForLua", data[1].itemId)
    if toolInfo == nil then
        return
    end
    self.m_stoneId = data[1].itemId
    self.ui.m_stoneNameLabel:setString(toolInfo:call("getName"))
    local curValue = toolInfo:call("getCNT")
    CCCommonUtilsForLua:call("createGoodsIcon", tonumber(data[1].itemId), self.ui.m_stoneIconNode, CCSize(44, 44))


    local needValue = data[1].value
    
    local effectNum = CCCommonUtilsForLua:call("getEffectValueByNum", 2381)
    if effectNum > 0 then
        needValue = math.floor(needValue * (100 - effectNum)/100)
    end
    local beEnough = true
    if curValue < needValue then
        -- self.ui.m_getBtn:setVisible(true)
        beEnough = false
    end

    if effectNum > 0 then
        local strV = "/" .. CC_ITOA_K(data[1].value)
        self.ui.m_needValueLabel:setString(strV)
        setLabelReduce(self.ui.m_needValueLabel, 2, needValue, beEnough, true)
        self.ui.m_reductRate:setVisible(true)
        local lblSize = self.ui.m_needValueLabel:getContentSize()
        self.ui.m_reductRate:setPositionX(self.ui.m_needValueLabel:getPositionX() + lblSize.width + 10)
        self.ui.m_reductRate:setString("-"..effectNum.."%")
    else
        local strV = "/" .. CC_ITOA_K(needValue)
        self.ui.m_needValueLabel:setString(strV)
    end
    local str = CC_ITOA_K(curValue)
    self.ui.m_valueLabel:setString(str)
    self.m_needCompose = false
    if needValue > curValue then 
        self.ui.m_valueLabel:setColor(cc.c3b(150, 58, 58))
        self.m_needCompose = true
    end
    self.ui.m_desLabel:setString(getLang("164997", needValue, toolInfo:call("getName")))
    self.m_stoneNeedValue = needValue
end

function DragonLvUpPopView:setTipsLabel(  )
    if self.m_stoneId then
        local tipsStr = ""
        local addStr = ""
        local isEnough = true
        local toolInfo = ToolController:call("getToolInfoByIdForLua", self.m_stoneId)
        if toolInfo == nil then 
            return
        end
        local targetNum = self.m_stoneNeedValue - toolInfo:call("getCNT") -- 需要合成的数量
        local targetCombineMap = {}
        if targetNum > 0 then 
            if self.m_stoneId >= 210488 and self.m_stoneId <= 210492 then 
                targetNum = targetNum * 4
                for targetId = self.m_stoneId-1 , 210488, -1 do

                    local tmpToolInfo = ToolController:call("getToolInfoByIdForLua", targetId)
                    if tmpToolInfo == nil then 
                        return 
                    end
                    local cnt = tmpToolInfo:call("getCNT")
                    if targetId == 210488 and cnt < targetNum then
                        isEnough = false
                        break
                    end 
                    targetCombineMap[targetId] = math.min(cnt, targetNum)
                    
                    if cnt >= targetNum then 
                        isEnough = true
                        break
                    end
                    targetNum = targetNum - targetCombineMap[targetId]
                    targetNum = targetNum  * 4
                    if targetNum == 0 then 
                        isEnough = true 
                        break 
                    end
                end
            end
        end

        for i,v in pairs(targetCombineMap) do
            if v ~= 0  then 
                local tmpToolInfo = ToolController:call("getToolInfoByIdForLua", i)
                if tmpToolInfo == nil then 
                    break
                end
                addStr = addStr .. getLang("167160", v, tmpToolInfo:call("getName"))  .. ", "
            end
        end
        if self.m_needCompose then
            if isEnough then
                self.ui.m_tipBtn:setVisible(true)
                self.ui.m_tipBtn:setEnabled(true)
                self.ui.m_getMoreBtn:setVisible(false)
                self.ui.m_getMoreBtn:setEnabled(false)
                self.ui.m_upgradeBtn:setEnabled(true)
                self.ui.m_tipsLabel:setString(getLang("167161", addStr, self.m_stoneNeedValue - toolInfo:call("getCNT") , toolInfo:call("getName")))
            else
                self.ui.m_tipBtn:setVisible(false)
                self.ui.m_tipBtn:setEnabled(false)
                self.ui.m_getMoreBtn:setVisible(true)
                self.ui.m_getMoreBtn:setEnabled(true)
                self.ui.m_upgradeBtn:setEnabled(false)
            end
        else
            self.ui.m_tipBtn:setVisible(false)
            self.ui.m_tipBtn:setEnabled(false)
            self.ui.m_getMoreBtn:setVisible(false)
            self.ui.m_getMoreBtn:setEnabled(false)
        end
    end
end

function DragonLvUpPopView:onClickMore(  )
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(tostring(self.m_stoneId))
    if view then
        PopupViewController:call("addPopupView", view)
    end
end

function DragonLvUpPopView:onCloseButtonClick(  )
	PopupViewController:call("removePopupView", self)
end

function DragonLvUpPopView:onEnter(  )
    registerScriptObserver(self, self.refreshView, "DragonLvUpView_refresh")
    registerScriptObserver(self, self.refreshView, "msg_dragon_refresh_view")
    registerScriptObserver(self, self.refreshView, "msg_dragon_upgrade_view")
	self:refreshView()
end


function DragonLvUpPopView:onExit(  )
    unregisterScriptObserver(self, "DragonLvUpView_refresh")
    unregisterScriptObserver(self, "msg_dragon_refresh_view")
    unregisterScriptObserver(self, "msg_dragon_upgrade_view")
end

function DragonLvUpPopView:onTouchBegan( x, y )
    if isTouchInside(self.ui.m_selectFrame1, x, y) and self.ui.m_selectFrame1:isVisible()  then
        self.ui.m_yesSprite1:setVisible(true)
        self.ui.m_yesSprite2:setVisible(false)
        self.m_type = 1
    elseif isTouchInside(self.ui.m_selectFrame2, x, y) and self.ui.m_selectFrame2:isVisible() then
        self.ui.m_yesSprite1:setVisible(false)
        self.ui.m_yesSprite2:setVisible(true)
        self.m_type = 0
    elseif isTouchInside(self.ui.m_tipBtn, x, y) and self.m_needCompose then 
        self.ui.m_tipsNode:setVisible(true)
        self.m_touch = true    
    end
	return true
end

function DragonLvUpPopView:onTouchMoved(x, y)
    if self.m_touch == true then 
        self.ui.m_tipsNode:setVisible(true)
    end
end

function DragonLvUpPopView:onTouchEnded(x, y)
    self.ui.m_tipsNode:setVisible(false)
    self.m_touch = false
end


return DragonLvUpPopView
