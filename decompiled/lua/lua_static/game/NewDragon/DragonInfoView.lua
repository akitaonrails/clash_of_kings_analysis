-- local DragonInfoView = class("DragonInfoView", function()
--         return cc.Layer:create()
--     end
-- )
local DragonInfoView = class("DragonInfoView", function() return PopupBaseView:call("create") end)
DragonInfoView.__index = DragonInfoView

local Drequire = Drequire
local oldLevel = 1
local oldExp = 1

------------------------------------------ DragonInfoView Start --------------------------------------------

function DragonInfoView:create(params)
	local view = DragonInfoView.new()
    Drequire("game.NewDragon.DragonInfoView_ui"):create(view)
	if view:initView(params) == false then
		return nil
	end
  	return view
end

function DragonInfoView:initView(params)
    CCLoadSprite:call("loadDynamicResourceByName", "newHero") 
    CCLoadSprite:call("loadDynamicResourceByName", "newHero2_face")
    CCLoadSprite:call("loadDynamicResourceByName", "hero_luckdraw_face")
    CCLoadSprite:call("loadDynamicResourceByName", "DragonInfoViewRes_face")
    self:setIsHDPanel(true)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self.m_uuid = params.uuid
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo ~= nil then
        oldLevel = dragonInfo:call("getLevel")
        oldExp = dragonInfo:call("getExp")
    end
    local winSize = cc.Director:getInstance():getIFWinSize()

    
    local extHeight = self:getExtendHeight()
    if CCCommonUtilsForLua:isIosAndroidPad() then
        self.ui.m_upNode:setPositionY(self.ui.m_upNode:getPositionY()+extHeight+70)
        self.ui.m_bigLvLabel:setPositionY(self.ui.m_bigLvLabel:getPositionY()-20)
        self.ui.m_detailTableView:setPositionY(self.ui.m_detailTableView:getPositionY() - (winSize.height - 2220 + 235))
        self.ui.m_detailTableView:setViewSize(cc.size(winSize.width, winSize.height - 2220 + 235))
    else
        self.ui.m_detailTableView:setPositionY(self.ui.m_detailTableView:getPositionY() - (winSize.height - 1136 + 235))

        self.ui.m_detailTableView:setViewSize(cc.size(winSize.width, winSize.height - 1136 + 235))
        -- self.ui.m_frameSpriteLeft:setContentSize(cc.size(21, 600+extHeight))
        self.ui.m_upNode:setPositionY(self.ui.m_upNode:getPositionY()+extHeight-40)
        self.ui.m_frameSpriteLeft:setScaleY((600+extHeight)/101)
        self.ui.m_frameSpriteRight:setScaleY((600+extHeight)/101)
    end
    self:refreshView()
    return true
end

function DragonInfoView:refreshUpgrade()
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

function DragonInfoView:refreshView()
    MyPrint("DragonInfoView:refreshView", self.m_uuid)
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end

    local itemId = dragonInfo:call("getItemId")
    self.ui.m_powerText:setString(getLang("164430", CC_CMDITOA(dragonInfo:call("getPower"))))
    self.ui.m_nextLevelInfo:setString(getLang("139100"))
    self.ui.m_stateLabel:setString("")
    self.ui.m_pColorLayer1:setColor(cc.c3b(52, 53, 54))
    self.ui.m_pColorLayer2:setColor(cc.c3b(52, 53, 54))
    self.ui.m_pColorLayer3:setColor(cc.c3b(52, 53, 54))
    self.ui.m_pColorLayer4:setColor(cc.c3b(62, 56, 19))
    self.ui.m_bg:setColor(cc.c3b(18, 19, 26))
   
    local frame = CCLoadSprite:call('getSF', 'normal_btn.png')
    if frame then
        self.ui.m_upgradeBtn:setBackgroundSpriteFrameForState(frame, CCControlStateNormal)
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
    end

    if dragonInfo:call("getUseFlag") == 1 then
        self.ui.m_stateLabel:setString(getLang("169629"))
    end
    local newLevel = dragonInfo:call("getLevel")
    if newLevel > oldLevel then
        for i=1,2 do
            local par = ParticleController:call("createParticle", string.format("DragonLvUp%d", i))
            self.ui.m_levelLabel:getParent():addChild(par)
            par:setPosition(self.ui.m_levelLabel:getPosition())
            par:setAutoRemoveOnFinish(true)
        end
    end
    self.ui.m_levelLabel:setString("Lv."..tostring(newLevel))
    self.ui.m_bigLvLabel:setString("Lv."..tostring(newLevel))
    local pro = 0
    local exp = dragonInfo:call("getExp")
    local totalExp = tonumber(CCCommonUtilsForLua:call("getPropById", dragonInfo:call("getItemId"), "exp"))
    if totalExp > 0 then
        pro = exp / totalExp
        pro = math.min(1, pro)
    end
    -- self.ui.m_expProgress = tolua.cast(self.ui.m_expProgress, "cc.ProgressTimer")
    -- self.ui.m_expProgress:setPercentage(pro * 100)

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




    self:setDetailData()

    self.ui:setTableViewDataSource("m_detailTableView", self.m_tableMessages)
    self:refreshSkillInfo()
    self:refreshEatInfo()
    self:setCostInfo()
end

function DragonInfoView:setDetailData(  )
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end

    local itemId = dragonInfo:call("getItemId")
    local nextLevelItemId = CCCommonUtilsForLua:call("getPropById", itemId, "nextLevelItemId")
    if nextLevelItemId == "" or nextLevelItemId == "0" then
        return
    end
    self.m_tableMessages = {}


    --攻击力
    local temp = tonumber(CCCommonUtilsForLua:call("getPropById", itemId, "attack"))
    temp = (temp + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.PowerEnhancePlus)) + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.PowerEnhance)

    local tempUp = tonumber(CCCommonUtilsForLua:call("getPropById", nextLevelItemId, "attack"))
    tempUp = (tempUp + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.PowerEnhancePlus)) * (1 + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.PowerEnhance) / 100)

    self.m_tableMessages[1] = {
        dialog = getLang("164988"),
        num = temp,
        plusValue = tostring(tempUp - temp),
    }
    --攻击范围
    temp = tonumber(CCCommonUtilsForLua:call("getPropById", itemId, "att_distance"))
    tempUp = tonumber(CCCommonUtilsForLua:call("getPropById", nextLevelItemId, "att_distance"))
    self.m_tableMessages[2] = {
        dialog = getLang("164989"),
        num = temp,
        plusValue = tostring(tempUp - temp),
    }
    --暴击几率
    temp = tonumber(CCCommonUtilsForLua:call("getPropById", itemId, "crit_rate"))
    temp = temp + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.CritRateEnhance)
    tempUp = tonumber(CCCommonUtilsForLua:call("getPropById", nextLevelItemId, "crit_rate"))
    tempUp = tempUp + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.CritRateEnhance)
    self.m_tableMessages[3] = {
        dialog = getLang("164990"),
        num = temp,
        plusValue = tostring(tempUp - temp),
    }
    --暴击伤害
    temp = tonumber(CCCommonUtilsForLua:call("getPropById", itemId, "crit_damage"))
    temp = temp + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.CritDamageEnhance)
    tempUp = tonumber(CCCommonUtilsForLua:call("getPropById", nextLevelItemId, "crit_damage"))
    tempUp = tempUp + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.CritRateEnhance)
    self.m_tableMessages[4] = {
        dialog = getLang("164991"),
        num = temp,
        plusValue = tostring(tempUp - temp),
    }
     --优先目标
    temp = tonumber(CCCommonUtilsForLua:call("getPropById", nextLevelItemId, "first_target"))
    temp = DragonController:call("getFristTargetName", temp)
    self.m_tableMessages[5] = {
        dialog = getLang("164993"),
        num = temp,
        plusValue = nil,
    }
    --攻击间隔
    temp = tonumber(CCCommonUtilsForLua:call("getPropById", nextLevelItemId, "att_interval"))
    self.m_tableMessages[6] = {
        dialog = getLang("164992"),
        num = temp,
        plusValue = nil,
    }
    --友好度上限
    temp = tonumber(CCCommonUtilsForLua:call("getPropById", itemId, "friendship"))
    tempUp = tonumber(CCCommonUtilsForLua:call("getPropById", nextLevelItemId, "friendship"))
    self.m_tableMessages[7] = {
        dialog = getLang("164994"),
        num = temp,
        plusValue = tostring(tempUp - temp),
    }

end

function DragonInfoView:onClickUpgrade()
    -- MyPrint("DragonInfoView:onClickUpgrade")
    -- local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    -- if dragonInfo == nil then
    --     return
    -- end

    -- local totalExp = tonumber(CCCommonUtilsForLua:call("getPropById", dragonInfo:call("getItemId"), "exp"))
    -- if dragonInfo:call("getExp") < totalExp then
    --     CCCommonUtilsForLua:call("flyHint", "", "", getLang("164456"))
    --     return
    -- end

    -- if not self.itemEnough then
    --     CCCommonUtilsForLua:call("flyHint", "", "", getLang("164457"))
    --     return
    -- end

    -- DragonController:call("upgradeDragon", self.m_uuid)
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end
    local params = {
        uuid = self.m_uuid,
        name = CCCommonUtilsForLua:call("getNameById", dragonInfo:call("getBaseId")),
    }
    local view = Drequire("game.NewDragon.DragonLvUpView"):create(self.m_uuid)
    PopupViewController:addPopupView(view)
end

function DragonInfoView:onClickResource()
    MyPrint("DragonInfoView:onClickResource")
    DragonController:call("addDragonExp", self.m_uuid, false, 1)
end

function DragonInfoView:onClickGold()
    MyPrint("DragonInfoView:onClickGold")
    DragonController:call("addDragonExp", self.m_uuid, true, 1)
end

function DragonInfoView:setCostInfo()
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

    --self.ui:setTableViewDataSource("m_pTableView21", data)

    local listNode = self.ui.m_pNode22
    listNode:removeAllChildren()
    local scrollView = cc.ScrollView:create()
    local viewSize = listNode:getContentSize()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    listNode:addChild(scrollView)
    
    local cellLua = Drequire("game.NewDragon.DragonInfoCell_New")
    local cellHeight = 60
    local totalHeight = #data * cellHeight
    local height = totalHeight - cellHeight
    for key, info in pairs(data) do
        local cellView = cellLua:create(key)
        cellView:refreshCell(info, key)
        scrollView:addChild(cellView)
        cellView:setPositionY(height)
        height = height - height
    end
    scrollView:setContentSize(cc.size(viewSize.width, totalHeight))
    scrollView:setContentOffset(cc.p(0, viewSize.height - totalHeight))
end

function DragonInfoView:refreshEatInfo()
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end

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
    elseif self.resourceType == 3 then 
        levelUpResMinus = DragonEffectNum.LevelUpFoodMinus
    elseif self.resourceType == 2 then 
        levelUpResMinus = DragonEffectNum.LevelUpIronMinus
    elseif self.resourceType == 1 then 
        levelUpResMinus = DragonEffectNum.LevelUpStoneMinus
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
    -- self.resourceCost = 100
    if oldResourceCost ~= self.resourceCost then 
        self.ui.m_resLabel:setString(getLang("139095", CC_ITOA_K(oldResourceCost)))
        setLabelReduce(self.ui.m_resLabel, 1, CC_ITOA_K(self.resourceCost), true)
    else
        self.ui.m_resLabel:setString(getLang("139095", CC_ITOA_K(self.resourceCost)))
    end
    if oldGoldCost ~= self.goldCost then 
        self.ui.m_goldLabel:setString(getLang("139095", CC_ITOA_K(oldGoldCost)))
        setLabelReduce(self.ui.m_goldLabel, 1, CC_ITOA_K(self.goldCost), true)
    else
        self.ui.m_goldLabel:setString(getLang("139095", CC_ITOA_K(self.goldCost)))
    end
    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_resBtn, "+"..CC_ITOA_K(self.expAddOnce).." EXP")
    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_goldBtn, "+"..CC_ITOA_K(self.expAddOnce).." EXP")
    self.ui.m_goldTipLabel:setString("")
    self.ui.m_goldBtn:setEnabled(true)
    if self.goldCost > GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold") then
        self.ui.m_goldTipLabel:setString(getLang("139096", CC_ITOA_K(GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold"))))
        self.ui.m_goldBtn:setEnabled(false)
    end
    self.ui.m_resTipLabel:setString("")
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
        self.ui.m_resTipLabel:setString(getLang("139096", CC_ITOA_K(nowHave)))
        self.ui.m_resBtn:setEnabled(false)
    end

    local totalExp = tonumber(CCCommonUtilsForLua:call("getPropById", itemId, "exp"))
    if dragonInfo:call("getExp") >= totalExp then
        self.ui.m_goldTipLabel:setString(getLang("139098"))
        self.ui.m_goldBtn:setEnabled(false)
        self.ui.m_resTipLabel:setString(getLang("139098"))
        self.ui.m_resBtn:setEnabled(false)
    end
end

function DragonInfoView:refreshSkillInfo()
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end

    local level = dragonInfo:call("getLevel")
    local dragonSkill = dragonInfo:call("getSkill")
    local skillTable = string.split(dragonSkill, "|")
    local nextSkillLevel = 0
    local nextSkillUuid = ""
    for i=1,#skillTable do
        local skillInfo = DragonController:call("getDragonSkillInfoByUuid", skillTable[i])
        if skillInfo ~= nil then
            local index = skillInfo:call("getIndex")
            local unLockLv = DragonController:call("getDragonSkillUnlockLevel", self.m_uuid, index)
            if unLockLv > level then
                if nextSkillLevel == 0 then
                    nextSkillLevel = unLockLv
                    nextSkillUuid = skillTable[i]
                end

                if unLockLv < nextSkillLevel then
                    nextSkillLevel = unLockLv
                    nextSkillUuid = skillTable[i]
                end
            end
        end
    end

    self.ui.m_skillNode:setVisible(false)
    if nextSkillLevel > 0 and nextSkillUuid ~= "" then
        local skillInfo = DragonController:call("getDragonSkillInfoByUuid", nextSkillUuid)
        if skillInfo == nil then
            return
        end
        local skillId = skillInfo:call("getItemId")
        self.ui.m_skillNode:setVisible(true)
        local skillId = skillInfo:call("getItemId")
        self.ui.m_skillNode:setVisible(true)
        if nextSkillLevel == level + 1 then
            self.ui.m_skillName:setString(getLang("164449", CCCommonUtilsForLua:call("getNameById", skillId)))
        elseif nextSkillLevel > level + 1 then
            self.ui.m_skillName:setString(getLang("164479", CCCommonUtilsForLua:call("getNameById", skillId), tostring(nextSkillLevel - level)))
        end
        local descDialog = CCCommonUtilsForLua:call("getPropById", skillId, "desc")
        MyPrint("descDialog ", descDialog)
        local descNum = DragonController:getDragonSkillDescValue(skillId, skillInfo:call("getLevel"))
        self.ui.m_skillDesc:setString(getLang(descDialog, "+" .. tostring(descNum)))
        -- local text = IFHyperlinkText:call("create", "<s 18><c ca965dff>"..getLang(descDialog, "+" .. tostring(descNum)), cc.size(500,0))
        -- text:setAnchorPoint(cc.p(0,1))
        -- self.ui.m_skillDescNode:removeAllChildren()
        -- self.ui.m_skillDescNode:addChild(text)

        local pic = CCCommonUtilsForLua:call("getIcon", skillId)
        local sf = CCLoadSprite:call("getSF", pic)
        if sf == nil then
            pic = "dragon_skill_1.png"
        end

        local spr = CCLoadSprite:call("createSprite", pic)
        CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 150, true)
        local quality = tonumber(CCCommonUtilsForLua:call("getPropById", skillId, "quality"))
        local colorBg = CCCommonUtilsForLua:call("getToolCircleBgByColor", quality)
        local sprBg = CCLoadSprite:call("createSprite", colorBg)
        CCCommonUtilsForLua:call("setSpriteMaxSize", sprBg, 150, true)
        self.ui.m_skillPicNode:removeAllChildren()
        -- self.ui.m_skillPicNode:addChild(sprBg)
        self.ui.m_skillPicNode:addChild(spr)
    end
    self.ui.m_skillAllTIps:setString("")
    if not self.ui.m_skillNode:isVisible() then
        self.ui.m_skillAllTIps:setString(getLang("164604"))
    end
end

function DragonInfoView:onEnter()
    MyPrint("DragonInfoView:onEnter")
    self:refreshView()
    registerScriptObserver(self, self.refreshView, "msg_dragon_refresh_view")
    registerScriptObserver(self, self.refreshUpgrade, "msg_dragon_upgrade_view")
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateLuckydayLbl(dt) end, 1, false)
    self:updateLuckydayLbl()
end

function DragonInfoView:onExit()
    unregisterScriptObserver(self, "msg_dragon_refresh_view")
    unregisterScriptObserver(self, "msg_dragon_upgrade_view")
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function DragonInfoView:onTouchBegan(x, y)
    return true
end

function DragonInfoView:onTouchMoved(x, y)

end

function DragonInfoView:onTouchEnded(x, y)

end


function DragonInfoView:updateLuckydayLbl(fdt)
    local luckyday = CLuckdayController:call("getInstance")
    if luckyday:call("checkLuckyDayType", 10) then
        self.ui.m_luckyDayReduceLbl:setVisible(true);
        self.ui.m_luckyDayReduceLbl:setString(luckyday:call("getLuckyDayEffectDialog"));
    else
        self.ui.m_luckyDayReduceLbl:setVisible(false);
    end
end
return DragonInfoView







