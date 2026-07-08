local DragonInfo_New = class("DragonInfo_New", function()
        return cc.Layer:create()
    end
)
DragonInfo_New.__index = DragonInfo_New

local Drequire = Drequire
local oldLevel = 1
local oldExp = 1
------------------------------------------ DragonInfo_New Start --------------------------------------------

function DragonInfo_New:create(params)
	local view = DragonInfo_New.new()
    Drequire("game.NewDragon.DragonInfo_New_ui"):create(view)
	if view:initView(params) == false then
		return nil
	end
  	return view
end

function DragonInfo_New:initView(params)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self.m_uuid = params.uuid
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo ~= nil then
        oldLevel = dragonInfo:call("getLevel")
        oldExp = dragonInfo:call("getExp")
    end

    if CCCommonUtilsForLua:call("checkBeIphoneX") then
        self.ui.m_upgradeBtn:setPositionY(self.ui.m_upgradeBtn:getPositionY() + Cocos_iPhoneXBottomSpace)
    end

    self:refreshView()
    return true
end

function DragonInfo_New:refreshUpgrade()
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

function DragonInfo_New:refreshView()
    MyPrint("DragonInfo_New:refreshView", self.m_uuid)
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end

    local itemId = dragonInfo:call("getItemId")
    self.ui.m_powerText:setString(getLang("164430", CC_CMDITOA(dragonInfo:call("getPower"))))
    self.ui.m_nextLevelInfo:setString(getLang("139100"))
    self.ui.m_stateLabel:setString("")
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


    -- self.ui.m_expProgress:setScaleX(pro)
    -- if false and exp > oldExp then
    --     self.ui.m_expNode:removeChildByTag(132)
        -- local par = ParticleController:call("createParticle", "DragonExpUp")
        -- -- self.ui.m_expProgress:getParent():addChild(par)
        -- self.ui.m_expNode:addChild(par)
        -- par:setTag(132)
        -- par:setAutoRemoveOnFinish(true)
    --     -- par:setPosition(cc.p(self.ui.m_expProgress:getPositionX() + self.ui.m_expProgress:getPercentage() / 100 * self.ui.m_expProgress:getContentSize().width, self.ui.m_expProgress:getPositionY()))
    -- end
    self.ui.m_expTxt:setString(tostring(dragonInfo:call("getExp")).."/"..tostring(totalExp))

    self.ui.m_attackNode:removeAllChildren()
    self.ui.m_attackDisNode:removeAllChildren()
    self.ui.m_critNode:removeAllChildren()
    self.ui.m_critDamageNode:removeAllChildren()
    self.ui.m_targetNode:removeAllChildren()
    self.ui.m_attackInterNode:removeAllChildren()
    self.ui.m_intimacyNode:removeAllChildren()
    local nextLevelItemId = CCCommonUtilsForLua:call("getPropById", itemId, "nextLevelItemId")
    if nextLevelItemId == "" or nextLevelItemId == "0" then
        return
    end

    --攻击力
    local temp = tonumber(CCCommonUtilsForLua:call("getPropById", itemId, "attack"))
    temp = (temp + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.PowerEnhancePlus)) + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.PowerEnhance)
    local str = getLang("164433",tostring(temp))
    local tempUp = tonumber(CCCommonUtilsForLua:call("getPropById", nextLevelItemId, "attack"))
    tempUp = (tempUp + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.PowerEnhancePlus)) 
    if tempUp - temp > 0 then
        str = str.."<c 16b301ff>+"..tostring(tempUp - temp)
    end
    str = "<s 18><c ca965dff>"..str
    local text = IFHyperlinkText:call("create",str,cc.size(250,0))
    text:setAnchorPoint(cc.p(0, 1))
    self.ui.m_attackNode:addChild(text)
    --攻击范围
    temp = tonumber(CCCommonUtilsForLua:call("getPropById", itemId, "att_distance"))
    str = getLang("164434",tostring(temp))
    tempUp = tonumber(CCCommonUtilsForLua:call("getPropById", nextLevelItemId, "att_distance"))
    if tempUp - temp > 0 then
        str = str.."<c 16b301ff>+"..tostring(tempUp - temp)
    end
    str = "<s 18><c ca965dff>"..str
    text = IFHyperlinkText:call("create",str,cc.size(250,0))
    text:setAnchorPoint(cc.p(0, 1))
    self.ui.m_attackDisNode:addChild(text)
    --暴击几率
    temp = tonumber(CCCommonUtilsForLua:call("getPropById", itemId, "crit_rate"))
    temp = temp + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.CritRateEnhance)
    str = getLang("164437",tostring(temp).."%")
    tempUp = tonumber(CCCommonUtilsForLua:call("getPropById", nextLevelItemId, "crit_rate"))
    tempUp = tempUp + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.CritRateEnhance)
    if tempUp - temp > 0 then
        str = str.."<c 16b301ff>+"..tostring(tempUp - temp).."%"
    end
    str = "<s 18><c ca965dff>"..str
    text = IFHyperlinkText:call("create",str,cc.size(250,0))
    text:setAnchorPoint(cc.p(0, 1))
    self.ui.m_critNode:addChild(text)
    --暴击伤害
    temp = tonumber(CCCommonUtilsForLua:call("getPropById", itemId, "crit_damage"))
    temp = temp + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.CritDamageEnhance)
    str = getLang("164436",tostring(temp).."%")
    tempUp = tonumber(CCCommonUtilsForLua:call("getPropById", nextLevelItemId, "crit_damage"))
    tempUp = tempUp + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.CritRateEnhance)
    if tempUp - temp > 0 then
        str = str.."<c 16b301ff>+"..tostring(tempUp - temp).."%"
    end
    str = "<s 18><c ca965dff>"..str
    text = IFHyperlinkText:call("create",str,cc.size(250,0))
    text:setAnchorPoint(cc.p(0, 1))
    self.ui.m_critDamageNode:addChild(text)
    --优先目标
    temp = tonumber(CCCommonUtilsForLua:call("getPropById", nextLevelItemId, "first_target"))
    str = getLang("164438", DragonController:call("getFristTargetName", temp))
    str = "<s 18><c ca965dff>"..str
    text = IFHyperlinkText:call("create",str,cc.size(250,0))
    text:setAnchorPoint(cc.p(0, 1))
    self.ui.m_targetNode:addChild(text)
    --攻击间隔
    temp = tonumber(CCCommonUtilsForLua:call("getPropById", nextLevelItemId, "att_interval"))
    str = getLang("164435",tostring(temp))
    str = "<s 18><c ca965dff>"..str
    text = IFHyperlinkText:call("create",str,cc.size(250,0))
    text:setAnchorPoint(cc.p(0, 1))
    self.ui.m_attackInterNode:addChild(text)
    --友好度上限
    temp = tonumber(CCCommonUtilsForLua:call("getPropById", itemId, "friendship"))
    str = getLang("164448",tostring(temp))
    tempUp = tonumber(CCCommonUtilsForLua:call("getPropById", nextLevelItemId, "friendship"))
    if tempUp - temp > 0 then
        str = str.."<c 16b301ff>+"..tostring(tempUp - temp)
    end
    str = "<s 18><c ca965dff>"..str
    text = IFHyperlinkText:call("create",str,cc.size(250,0))
    text:setAnchorPoint(cc.p(0, 1))
    self.ui.m_intimacyNode:addChild(text)

    self:refreshSkillInfo()
    self:refreshEatInfo()
    self:setCostInfo()
end

function DragonInfo_New:onClickUpgrade()
    MyPrint("DragonInfo_New:onClickUpgrade")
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

function DragonInfo_New:onClickResource()
    MyPrint("DragonInfo_New:onClickResource")
    DragonController:call("addDragonExp", self.m_uuid, false, 1)
end

function DragonInfo_New:onClickGold()
    MyPrint("DragonInfo_New:onClickGold")
    DragonController:call("addDragonExp", self.m_uuid, true, 1)
end

function DragonInfo_New:setCostInfo()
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

    -- self.ui:setTableViewDataSource("m_pTableView21", data)
    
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

function DragonInfo_New:refreshEatInfo()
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
        setLabelReduce(self.ui.m_resLabel, 1, CC_ITOA_K(self.goldCost), true)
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

function DragonInfo_New:refreshSkillInfo()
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
        if nextSkillLevel == level + 1 then
            self.ui.m_skillName:setString(getLang("164449", CCCommonUtilsForLua:call("getNameById", skillId)))
        elseif nextSkillLevel > level + 1 then
            self.ui.m_skillName:setString(getLang("164479", CCCommonUtilsForLua:call("getNameById", skillId), tostring(nextSkillLevel - level)))
        end
        local descDialog = CCCommonUtilsForLua:call("getPropById", skillId, "desc")
        MyPrint("descDialog ", descDialog)
        local descNum = DragonController:getDragonSkillDescValue(skillId, skillInfo:call("getLevel"))
        local text = IFHyperlinkText:call("create", "<s 18><c ca965dff>"..getLang(descDialog, "+" .. tostring(descNum)), cc.size(500,0))
        text:setAnchorPoint(cc.p(0,1))
        self.ui.m_skillDescNode:removeAllChildren()
        self.ui.m_skillDescNode:addChild(text)

        local pic = CCCommonUtilsForLua:call("getIcon", skillId)
        local sf = CCLoadSprite:call("getSF", pic)
        if sf == nil then
            pic = "dragon_skill_1.png"
        end

        local spr = CCLoadSprite:call("createSprite", pic)
        CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 90, true)
        local quality = tonumber(CCCommonUtilsForLua:call("getPropById", skillId, "quality"))
        local colorBg = CCCommonUtilsForLua:call("getToolCircleBgByColor", quality)
        local sprBg = CCLoadSprite:call("createSprite", colorBg)
        CCCommonUtilsForLua:call("setSpriteMaxSize", sprBg, 90, true)
        self.ui.m_skillPicNode:removeAllChildren()
        self.ui.m_skillPicNode:addChild(sprBg)
        self.ui.m_skillPicNode:addChild(spr)
    end
    self.ui.m_skillAllTIps:setString("")
    if not self.ui.m_skillNode:isVisible() then
        self.ui.m_skillAllTIps:setString(getLang("164604"))
    end
end

function DragonInfo_New:onEnter()
    MyPrint("DragonInfo_New:onEnter")
    self:refreshView()
    registerScriptObserver(self, self.refreshView, "msg_dragon_refresh_view")
    registerScriptObserver(self, self.refreshUpgrade, "msg_dragon_upgrade_view")
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateLuckydayLbl(dt) end, 1, false)
    self:updateLuckydayLbl()
end

function DragonInfo_New:onExit()
    unregisterScriptObserver(self, "msg_dragon_refresh_view")
    unregisterScriptObserver(self, "msg_dragon_upgrade_view")
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function DragonInfo_New:onTouchBegan(x, y)
    return true
end

function DragonInfo_New:onTouchMoved(x, y)
end

function DragonInfo_New:onTouchEnded(x, y)
end


function DragonInfo_New:updateLuckydayLbl(fdt)
    local luckyday = CLuckdayController:call("getInstance")
    if luckyday:call("checkLuckyDayType", 10) then
        self.ui.m_luckyDayReduceLbl:setVisible(true);
        self.ui.m_luckyDayReduceLbl:setString(luckyday:call("getLuckyDayEffectDialog"));
    else
        self.ui.m_luckyDayReduceLbl:setVisible(false);
    end
end
return DragonInfo_New







