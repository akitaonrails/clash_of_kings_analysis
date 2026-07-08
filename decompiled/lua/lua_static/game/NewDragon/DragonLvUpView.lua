local DragonLvUpView = class("DragonLvUpView", function() return PopupBaseView:call("create") end)
DragonLvUpView.__index = DragonLvUpView

function DragonLvUpView:create(uuid)
	local ret = DragonLvUpView.new()
    Drequire("game.NewDragon.DragonLvUpView_ui"):create(ret, 1)
    if ret:initView(uuid) == false then
        return nil
    end
    return ret
end

function DragonLvUpView:initView( uuid )
	-- self.m_data = params
	CCLoadSprite:call("loadDynamicResourceByName", "newHero") 
    CCLoadSprite:call("loadDynamicResourceByName", "newHero2_face")
    CCLoadSprite:call("loadDynamicResourceByName", "hero_luckdraw_face")
    CCLoadSprite:call("loadDynamicResourceByName", "DragonInfoViewRes_face")


	self.m_uuid = uuid
	self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
	self.touchLayer:setSwallowsTouches(false)
	if not CCCommonUtilsForLua:isFunOpenByKey("dragon_one_key_upgrade") then
		self.ui.m_quickUpgradeBtn:setEnabled(false)
		self.ui.m_quickUpgradeBtn:setVisible(false)
		self.ui.m_upgradeBtn:setPositionX(315)
	end
end

function DragonLvUpView:refreshView()
	local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
	if dragonInfo == nil then
        return
    end

	local frame = CCLoadSprite:call('getSF', 'normal_btn.png')
    if frame then
    	self.ui.m_quickUpgradeBtn:setBackgroundSpriteFrameForState(frame, CCControlStateNormal)
        self.ui.m_upgradeBtn:setBackgroundSpriteFrameForState(frame, CCControlStateNormal)
        self.ui.m_quickUpgradeBtn:setBackgroundSpriteFrameForState(frame, CCControlStateHighlighted)
        self.ui.m_upgradeBtn:setBackgroundSpriteFrameForState(frame, CCControlStateHighlighted)
        -- self._getBtn[i]:setBackgroundSpriteFrameForState(frame, CCControlStateDisabled)
    end
    frame = CCLoadSprite:call('getSF', 'senior_btn.png')
    if frame then 
        self.ui.m_resBtn:setBackgroundSpriteFrameForState(frame, CCControlStateNormal)
        self.ui.m_goldBtn:setBackgroundSpriteFrameForState(frame, CCControlStateNormal)
        self.ui.m_resBtn:setBackgroundSpriteFrameForState(frame, CCControlStateHighlighted)
        self.ui.m_goldBtn:setBackgroundSpriteFrameForState(frame, CCControlStateHighlighted)
    end
    frame = CCLoadSprite:call('getSF', 'disable_btn.png')
    if frame then 
        self.ui.m_resBtn:setBackgroundSpriteFrameForState(frame, CCControlStateDisabled)
        self.ui.m_goldBtn:setBackgroundSpriteFrameForState(frame, CCControlStateDisabled)
        self.ui.m_upgradeBtn:setBackgroundSpriteFrameForState(frame, CCControlStateDisabled)
        self.ui.m_quickUpgradeBtn:setBackgroundSpriteFrameForState(frame, CCControlStateDisabled)
    end

    local name = CCCommonUtilsForLua:call("getNameById", dragonInfo:call("getBaseId"))
    self.ui.m_nameLabel:setString(name)



    local level = dragonInfo:call("getLevel")
    self.ui.m_levelLabel:setString("Lv."..tostring(level))
   

    local pro = 0
    local exp = dragonInfo:call("getExp")
    local totalExp = tonumber(CCCommonUtilsForLua:call("getPropById", dragonInfo:call("getItemId"), "exp"))
    if totalExp > 0 then
        pro = exp / totalExp
        pro = math.min(1, pro)
    end

    local oldPro = self.ui.m_expProgress:getScaleX()
    if pro-oldPro > 0 then
        self.ui.m_expProgress:stopAllActions()
        self.ui.m_parBarNode:stopAllActions()

        local function callback() 
            local nowScale = self.ui.m_expProgress:getScaleX()
            self.ui.m_expProgress2:setScaleX(nowScale)

            self.ui.m_parBarNode2:removeAllChildren()
            local par1 = ParticleController:call("createParticle", "long_shengjibaoji1")
            par1:setPosition(ccp(-10,-4))
            self.ui.m_parBarNode2:addChild(par1)
            par1:setAutoRemoveOnFinish(true)

            local par2 = ParticleController:call("createParticle", "long_shengjibaoji2")
            par2:setPosition(ccp(10,-4))
            self.ui.m_parBarNode2:addChild(par2)
            par2:setAutoRemoveOnFinish(true)
        end
        local callfunc= cc.CallFunc:create(callback)

        local tint1 = cc.TintTo:create(0.1, 0, 220, 255)
        local tint2 = cc.TintTo:create(0.1, 255, 255, 255)
        local seq = cc.Sequence:create(tint2, tint1, nil)
        local repeatSeq = cc.Repeat:create(seq, 2)
        local scaleto = cc.ScaleTo:create(0.4, pro, 1)
        local seq2 = cc.Sequence:create(scaleto, callfunc, nil)

        self.ui.m_expProgress:runAction(seq2)
        self.ui.m_expProgress:runAction(repeatSeq)

        self.ui.m_parBarNode:removeAllChildren()
        local par = ParticleController:call("createParticle", "DragonExpUp")
        self.ui.m_parBarNode:addChild(par)
        par:setAutoRemoveOnFinish(true)

        local totalWidth = 360
        local oldPox = self.ui.m_parBarNode:getPositionX()
        local oldPoy = self.ui.m_parBarNode:getPositionY()
        self.ui.m_parBarNode:setPositionX(oldPox + totalWidth*oldPro)
        local newPox = oldPox + totalWidth*pro
        local moveTo = cc.MoveTo:create(0.4, ccp(newPox, oldPoy))
        self.ui.m_parBarNode:runAction(moveTo)
    else 
        self.ui.m_expProgress:setScaleX(pro)
        self.ui.m_expProgress2:setScaleX(pro)
    end

    self.ui.m_expTxt:setString(tostring(dragonInfo:call("getExp")).."/"..tostring(totalExp))
    self:refreshEatInfo()
    self:setCostInfo()

end

function DragonLvUpView:setCostInfo(  )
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
    local totalExp = tonumber(CCCommonUtilsForLua:call("getPropById", dragonInfo:call("getItemId"), "exp"))
    data[#data + 1] = { uuid = self.m_uuid, itemType = 0, itemId = 0, value = totalExp}
    dump(data, "DragonLvUpView:setCostInfo")
    self.ui:setTableViewDataSource("m_pTableView21", data)
end

function DragonLvUpView:refreshEatInfo(  )
	local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end
    self.ui.m_noSprite1:setVisible(false)
    self.ui.m_noSprite2:setVisible(false)
    self.ui.m_yesSprite1:setVisible(true)
    self.ui.m_yesSprite2:setVisible(true)
    local itemId = dragonInfo:call("getItemId")
    self.resourceType = WorldResourceType.Wood
    self.resourceCost = 0
    local resCost = CCCommonUtilsForLua:call("getPropById", itemId, "exp_resource")
    local resTbl = string.split(resCost, ";")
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
    self.expAddOnce = tonumber(CCCommonUtilsForLua:call("getPropById", itemId, "exp_once"))
    self.goldCost = tonumber(CCCommonUtilsForLua:call("getPropById", itemId, "exp_gold")) * (1 - CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.LevelUpGoldMinus) / 100)
    local oldGoldCost = self.goldCost

    local pic = CCCommonUtilsForLua:call("getResourceIconByType", self.resourceType)
    local spr = CCLoadSprite:call("createSprite", pic)
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 50, true)
    self.ui.m_resPicNode:removeAllChildren()
    self.ui.m_resPicNode:addChild(spr)
    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_resBtn, "+"..CC_ITOA_K(self.expAddOnce).." EXP")
    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_goldBtn, "+"..CC_ITOA_K(self.expAddOnce).." EXP")
    self.ui.m_goldBtn:setEnabled(true)
    if self.goldCost > GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold") then
        self.ui.m_goldBtn:setEnabled(false)
        self.ui.m_yesSprite2:setVisible(false)
        self.ui.m_noSprite2:setVisible(true)
    end

    
    self.ui.m_resBtn:setEnabled(true)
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
    if self.resourceCost > nowHave then
        self.ui.m_resBtn:setEnabled(false)
        self.ui.m_yesSprite1:setVisible(false)
        self.ui.m_noSprite1:setVisible(true)
    end

    if oldResourceCost ~= self.resourceCost then 
        self.ui.m_resLabel:setString( CC_ITOA_K(oldResourceCost).."/"..CC_ITOA_K(nowHave) )
        setLabelReduce(self.ui.m_resLabel, 1, CC_ITOA_K(self.resourceCost), true)
    else
        self.ui.m_resLabel:setString( CC_ITOA_K(self.resourceCost).."/"..CC_ITOA_K(nowHave))
    end
    if oldGoldCost ~= self.goldCost then 
        self.ui.m_goldLabel:setString( CC_ITOA_K(oldGoldCost).."/"..CC_ITOA_K(GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold")))
        setLabelReduce(self.ui.m_goldLabel, 1, CC_ITOA_K(self.goldCost), true)
    else
        self.ui.m_goldLabel:setString( CC_ITOA_K(self.goldCost).."/"..CC_ITOA_K(GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold")))
    end

    local totalExp = tonumber(CCCommonUtilsForLua:call("getPropById", itemId, "exp"))
    if dragonInfo:call("getExp") >= totalExp then
        self.ui.m_goldBtn:setEnabled(false)
        self.ui.m_resBtn:setEnabled(false)
        self.ui.m_noSprite1:setVisible(false)
        self.ui.m_noSprite2:setVisible(false)
        self.ui.m_yesSprite1:setVisible(false)
        self.ui.m_yesSprite2:setVisible(false)
    end

    local level = dragonInfo:call("getLevel")
    if level >= self:getMaxDragonLv() then 
        self.ui.m_resBtn:setEnabled(false)
        self.ui.m_goldBtn:setEnabled(false)
        self.ui.m_upgradeBtn:setEnabled(false)
        self.ui.m_quickUpgradeBtn:setEnabled(false)
    end
end

function DragonLvUpView:refreshUpgrade()
    self.ui.m_parBarNode2:removeAllChildren()
    local par1 = ParticleController:call("createParticle", "long_shengji1")
    par1:setPosition(ccp(-180,0))
    self.ui.m_parBarNode2:addChild(par1)

    local par2 = ParticleController:call("createParticle", "long_shengji2")
    par2:setPosition(ccp(0,10))
    self.ui.m_parBarNode2:addChild(par2)

    local par3 = ParticleController:call("createParticle", "long_shengji3")
    par3:setPosition(ccp(180,0))
    self.ui.m_parBarNode2:addChild(par3)

    local par4 = ParticleController:call("createParticle", "long_shengji4")
    par4:setPosition(ccp(0,-10))
    self.ui.m_parBarNode2:addChild(par4)

    for i=1,4 do
        local parR = ParticleController:call("createParticle", "shengjifx"..tostring(i))
        parR:setPosition(ccp(-180,0))
        self.ui.m_parBarNode2:addChild(parR)
    end
end

function DragonLvUpView:onClickUpgrade(  )
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end

    local totalExp = tonumber(CCCommonUtilsForLua:call("getPropById", dragonInfo:call("getItemId"), "exp"))
    if dragonInfo:call("getExp") < totalExp then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("164456"))
        return
    end

    if not self.itemEnough then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("164457"))
        return
    end

    DragonController:call("upgradeDragon", self.m_uuid)
end

function DragonLvUpView:onClickQuickUpgrade()
	MyPrint("DragonLvUpView:onClickQuickUpgrade", self.m_uuid)
	local view = Drequire("game.NewDragon.DragonLvUpPopView"):create(self.m_uuid)
	PopupViewController:addPopupView(view)
end

function DragonLvUpView:onClickResource()
    MyPrint("DragonLvUpView:onClickResource")
    DragonController:call("addDragonExp", self.m_uuid, false, 1)
end

function DragonLvUpView:onClickGold()
    MyPrint("DragonLvUpView:onClickGold")
    DragonController:call("addDragonExp", self.m_uuid, true, 1)
end

function DragonLvUpView:onCloseButtonClick(  )


	PopupViewController:call("removePopupView",self)

end

function DragonLvUpView:getMaxDragonLv( ) -- 获得该条龙最高能达到的等级
    local xmlData = CCCommonUtilsForLua:getGroupByKey("dragon_new")
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    local baseId = CCCommonUtilsForLua:getPropById(dragonInfo:call("getItemId"), "base_id")
    local maxLv = 1
    for k, v in pairs(xmlData) do
        if v.base_id == baseId then 
            maxLv = math.max(maxLv, tonumber(v.level))
        end
    end
    return maxLv
end
function DragonLvUpView:onEnter(  )
	self:refreshView()
	registerScriptObserver(self, self.refreshView, "msg_dragon_refresh_view")
	registerScriptObserver(self, self.refreshUpgrade, "msg_dragon_upgrade_view")
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateLuckydayLbl(dt) end, 1, false)
    self:updateLuckydayLbl()
end


function DragonLvUpView:onExit(  )
	unregisterScriptObserver(self, "msg_dragon_refresh_view")
    unregisterScriptObserver(self, "msg_dragon_upgrade_view")
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function DragonLvUpView:onTouchBegan( x, y )
	return true
end


function DragonLvUpView:updateLuckydayLbl(fdt)
    local luckyday = CLuckdayController:call("getInstance")
    if luckyday:call("checkLuckyDayType", 10) then
        self.ui.m_luckyDayReduceLbl:setVisible(true);
        self.ui.m_luckyDayReduceLbl:setString(luckyday:call("getLuckyDayEffectDialog"));
    else
        self.ui.m_luckyDayReduceLbl:setVisible(false);
    end
end

return DragonLvUpView