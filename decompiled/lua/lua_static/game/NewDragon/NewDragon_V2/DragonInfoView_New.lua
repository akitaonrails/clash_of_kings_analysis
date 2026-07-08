--新版龙一键升级界面
local DragonInfoView_New = class("DragonInfoView_New", function() return PopupBaseView:call("create") end)
DragonInfoView_New.__index = DragonInfoView_New

local Drequire = Drequire
local oldLevel = 1
local oldExp = 1
local DragonColor={
    [1]="BG_zhuangbeikuang_bai.png",
    [2]="BG_zhuangbeikuang_lv.png",
    [3]="BG_zhuangbeikuang_lan.png",
    [4]="BG_zhuangbeikuang_zi.png",
    [5]="BG_zhuangbeikuang_cheng.png",
    [6]="BG_zhuangbeikuang_jin.png",
}
-------------------  DragonImmediatelyLevelUpCmd START   -----------------------
local DragonImmediatelyLevelUpCmd = class("DragonImmediatelyLevelUpCmd", LuaCommandBase) -- 一键升级协议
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
    CCSafeNotificationCenter:postNotification("msg.showLevelUpSuccessView", params)
    -- CCCommonUtilsForLua:call("flyHint", "", "", getLang("164826"))--升级成功
    return true
end
-------------------  DragonImmediatelyLevelUpCmd END   -----------------------

------------------------------------------ DragonInfoView_New Start --------------------------------------------

function DragonInfoView_New:create(params)
	local view = DragonInfoView_New.new()
    Drequire("game.NewDragon.NewDragon_V2.DragonInfoView_New_ui"):create(view)
	if view:initView(params) == false then
		return nil
	end
  	return view
end

function DragonInfoView_New:initView(params)
    CCLoadSprite:call("loadDynamicResourceByName", "newHero") 
    CCLoadSprite:call("loadDynamicResourceByName", "newHero2_face")
    CCLoadSprite:call("loadDynamicResourceByName", "hero_luckdraw_face")
    CCLoadSprite:call("loadDynamicResourceByName", "DragonInfoView_NewRes_face")
    self:setIsHDPanel(true)
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self.m_uuid = params.uuid

    self.ui.btn_label:setString(getLang("4200154"))
    -- self.ui.m_selectTip:setString(getLang("4200153"))
    self.m_type = -1 -- 0：金币；1：资源；-1: 未选择
    -- self.ui.m_yesSprite1:setVisible(false)
    -- self.ui.m_yesSprite2:setVisible(false)
    self.ui.m_upgradeBtn:setEnabled(false)

    local winSize = cc.Director:getInstance():getIFWinSize()

    LuaScriptGuideController:getInstance():addUI("DragonL_LevelUp_INF_2", self.ui.m_upgradeBtn)
    LuaScriptGuideController:getInstance():addUI("DragonL_LevelUp_INF_3", self.ui.m_backBtn)

    local extHeight = self:getExtendHeight()
    self:refreshView()

    self:initCResponseHandler()

    return true
end

--取消升级进度条
function DragonInfoView_New:refreshUpgrade()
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

function DragonInfoView_New:showDownNodeInfo( )
    
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end

    self:setResCostInfo()
    self:setStoneCostInfo()
    self:setTipsLabel()
end

function DragonInfoView_New:setResCostInfo( ... )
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
    --取消金币升级选项
    -- self.ui.m_selectFrame1:setVisible(true)
    -- self.ui.m_unableSelectFrame1:setVisible(false)
    -- self.ui.m_selectFrame2:setVisible(true)
    -- self.ui.m_unableSelectFrame2:setVisible(false)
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
    --取消金币升级选项
    -- self.goldCost = tonumber(CCCommonUtilsForLua:call("getPropById", itemId, "exp_gold")) * (1 - CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.LevelUpGoldMinus) / 100)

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

    self.ui.m_resNumLabel:setString( CC_ITOA_K(nowHave).."/"..CC_ITOA_K(self.resourceCost*needCount) )
    --取消金币升级选项
    -- self.ui.m_goldNumLabel:setString( CC_ITOA_K(self.goldCost*needCount).."/"..CC_ITOA_K(GlobalData:call("shared"):getProperty("playerInfo"):getProperty("gold")))
    if self.resourceCost*needCount > nowHave then 
        self.ui.m_resNumLabel:setColor(cc.c3b(150, 58, 58))
        self.ui.m_getMoreRes:setVisible(true)        
        self.ui.m_resNOSpr1:setVisible(true)
        self.ui.m_resYesSpr1:setVisible(false)
        -- self.ui.m_selectFrame1:setVisible(false)
        -- self.ui.m_unableSelectFrame1:setVisible(true)
    else
        self.ui.m_resNOSpr1:setVisible(false)
        self.ui.m_resYesSpr1:setVisible(true)
        self.ui.m_getMoreRes:setVisible(false)
        self.m_type = 1
        self.ui.m_upgradeBtn:setEnabled(true)
    end
--[[ 取消金币升级选项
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
    -- elseif self.m_type == 0 then 
    --     self.ui.m_upgradeBtn:setEnabled(true)
    --     self.ui.m_yesSprite1:setVisible(false)
    --     self.ui.m_yesSprite2:setVisible(true)
    elseif self.m_type == 1 then 
        self.ui.m_upgradeBtn:setEnabled(true)
        -- self.ui.m_yesSprite1:setVisible(true)
        -- self.ui.m_yesSprite2:setVisible(false)
    end ]]
end

function DragonInfoView_New:setStoneCostInfo( ... )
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
        local strV = CC_ITOA_K(data[1].value)
        self.ui.m_needValueLabel:setString(strV)
        setLabelReduce(self.ui.m_needValueLabel, 2, needValue, beEnough, true)
        self.ui.m_reductRate:setVisible(true)
        local lblSize = self.ui.m_needValueLabel:getContentSize()
        self.ui.m_reductRate:setPositionX(self.ui.m_needValueLabel:getPositionX() + lblSize.width + 10)
        self.ui.m_reductRate:setString("-"..effectNum.."%")
    else
        local strV = CC_ITOA_K(needValue)
        self.ui.m_needValueLabel:setString(strV)
    end
    local str = CC_ITOA_K(curValue)
    self.ui.m_valueLabel:setString(str.."/")
    self.m_needCompose = false
    if needValue > curValue then 
        self.ui.m_needValueLabel:setColor(cc.c3b(124, 187, 148))
        self.m_needCompose = true
    end
    self.m_stoneNeedValue = needValue
end

function DragonInfoView_New:setTipsLabel( ... )
    if self.m_stoneId then
        local tipsStr = ""
        local addStr = ""
        local isEnough = false --默认应该是不够，没有任何魔法石时下面的循环体一次也进不去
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
                self.ui.m_getMoreBtn:setVisible(false)
                self.ui.m_getMoreBtn:setEnabled(false)
                self.ui.m_resYesSpr2:setVisible(true)
                self.ui.m_resNOSpr2:setVisible(false)
                self.ui.m_upgradeBtn:setEnabled(true)
                self.ui.m_tipsLabel:setString(getLang("167161", addStr, self.m_stoneNeedValue - toolInfo:call("getCNT") , toolInfo:call("getName")))
            else
                self.ui.m_tipBtn:setVisible(false)
                self.ui.m_isEnoughLabel:setVisible(false)
                self.ui.m_getMoreBtn:setVisible(true)
                self.ui.m_getMoreBtn:setEnabled(true)
                self.ui.m_upgradeBtn:setEnabled(false)
                self.ui.m_resYesSpr2:setVisible(false)
                self.ui.m_resNOSpr2:setVisible(true)
            end
        else
            self.ui.m_tipBtn:setVisible(false)
            self.ui.m_getMoreBtn:setVisible(false)
            self.ui.m_getMoreBtn:setEnabled(false)
            self.ui.m_resYesSpr2:setVisible(true)
            self.ui.m_resNOSpr2:setVisible(false)

        end
    end
end

function DragonInfoView_New:onClickMore(  )
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(tostring(self.m_stoneId))
    if view then
        PopupViewController:call("addPopupView", view)
    end
end

function DragonInfoView_New:onClickGetRes()
    local view = Drequire("game.CommonPopup.UseResToolView"):create(self.resourceType)
    if view then
        self:onClickBack()
        PopupViewController:addPopupInView(view)
    end
end

function DragonInfoView_New:setDragonInfo()
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end
    local name = dragonInfo:call("getName")
    local level = dragonInfo:call("getLevel")
    local state = dragonInfo:call("getState")
  
    local NickName = dragonInfo:call("getNickName")
    local headPic = dragonInfo:call("getHeadPic")
   
    self.dragonId = dragonInfo:call("getBaseId")
    if NickName == "" then
        self.ui.m_DragonTitle:setString(getLang(name))
    else
        self.ui.m_DragonTitle:setString(NickName)
    end

    self.ui.m_levelTxt1:setString(getLang("5600244")..":")
    self.ui.m_levelTxt2:setString(tostring(level))

    local spritePic = CCLoadSprite:call("createSprite", headPic)
    -- spritePic:setPosition(0,80)
    self.ui.m_head:addChild(spritePic)

    --切换底色
    local color = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup", "dragon_base", dragonInfo:call("getBaseId"), "color"))
    local sprBG = DragonColor[color+1]
    local sf = CCSpriteFrameCache:sharedSpriteFrameCache():spriteFrameByName(sprBG)
    if sf then
        self.ui.m_colorBg:setSpriteFrame(sf)
    end
    

    itemId = dragonInfo:call("getItemId")
    local nextLevelItemId = CCCommonUtilsForLua:call("getPropById", itemId, "nextLevelItemId")
    local function setNextLevelData(type,value)      
        if nextLevelItemId == "" or nextLevelItemId == "0" then
            self.ui.m_attackPlus:setString("")
            self.ui.m_ratePlus:setString("")
            self.ui.m_ratePlus:setString("")
            self.ui.m_upgradeBtn:setEnabled(false)
            self.ui.m_skillAllTIps:setString(getLang("164604"))
            return
        end
        local temp = 0
        if type == 'attack' then
            temp = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_new", nextLevelItemId, "attack"))
            temp = (temp + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.PowerEnhancePlus)) + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.PowerEnhance)
            if temp > value then
                local text = "+"..(temp-value)
                self.ui.m_attackPlus:setString(text)
                local posX = self.ui.m_AttackLabel:getPositionX()
                local _width = self.ui.m_AttackLabel:getContentSize().width
                self.ui.m_attackPlus:setPositionX(posX + _width)
            else
                self.ui.m_attackPlus:setString("")
            end
        elseif type == 'crit_rate' then
            temp = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_new", nextLevelItemId, "crit_rate"))
            temp = temp + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.CritRateEnhance)
            if temp > value then
                local text = "+"..(temp-value)
                self.ui.m_ratePlus:setString(text)
                local posX = self.ui.m_DoubleLabel:getPositionX()
                local _width = self.ui.m_DoubleLabel:getContentSize().width
                self.ui.m_ratePlus:setPositionX(posX + _width)
            else
                self.ui.m_ratePlus:setString("")
            end
        elseif type =='crit_damage' then
            temp = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_new", nextLevelItemId, "crit_damage"))
            temp = temp + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.CritDamageEnhance)
            if temp > value then
                local text = "+"..(temp-value)
                self.ui.m_damagePlus:setString(text)
                local posX = self.ui.m_damageLabel:getPositionX()
                local _width = self.ui.m_damageLabel:getContentSize().width
                self.ui.m_damagePlus:setPositionX(posX + _width)
            else
                self.ui.m_damagePlus:setString("")
            end
        end
    end    
    --攻击力
    local attack = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_new", itemId, "attack"))
    attack = (attack + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.PowerEnhancePlus)) + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.PowerEnhance)
    self.ui.m_AttackLabel:setString(getLang("9200433")..": "..tostring(CC_CMDITOA(attack)))
    setNextLevelData('attack',attack)
    --暴击几率
    local criteRate = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_new", itemId, "crit_rate"))
    criteRate = criteRate + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.CritRateEnhance)
    self.ui.m_DoubleLabel:setString(getLang("4200056")..": "..tostring(CC_CMDITOA(criteRate)).."%")
    setNextLevelData('crit_rate',criteRate)
    --暴击伤害
    local criteDamage = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_new", itemId, "crit_damage"))
    criteDamage = criteDamage + CCCommonUtilsForLua:call("getEffectValueByNum", DragonEffectNum.CritDamageEnhance)
    self.ui.m_damageLabel:setString(getLang("4200057")..": "..tostring(CC_CMDITOA(criteDamage)).."%")
    setNextLevelData('crit_damage',criteDamage)
    
end

function DragonInfoView_New:refreshView()  
    -- self:setProgressData()
    self:showDownNodeInfo()
    self:refreshSkillInfo()
    self:setDragonInfo()
end

--取消升级进度条
function DragonInfoView_New:setProgressData()
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end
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
end

function DragonInfoView_New:setLevelUpDetailData(  )
    local dragonInfo = DragonController:call("getDragonInfoByUuid", self.m_uuid)
    if dragonInfo == nil then
        return
    end

    local itemId = dragonInfo:call("getItemId")
    local nextLevelItemId = CCCommonUtilsForLua:call("getPropById", itemId, "nextLevelItemId")
    if nextLevelItemId == "" or nextLevelItemId == "0" then
        return
    end
end

function DragonInfoView_New:onClickUpgrade()
    if not self.ui.m_upgradeBtn:isEnabled() then
        self.ui.m_upgradeBtn:setEnabled(false)
        return
    end
    if self.m_type ~= -1 then
        local cmd = DragonImmediatelyLevelUpCmd.create(self.m_uuid, self.m_type)
        cmd:send()
        self.ui.m_upgradeBtn:setEnabled(false)
        return true
    else
        MyPrint("DragonLvUpPopView:onClickUpgrade. didn't select type!!") -- 未选择类型
    end
    return false
end

function DragonInfoView_New:refreshSkillInfo()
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
        local descNum = DragonController:getDragonSkillDescValue(skillId, skillInfo:call("getLevel"), true, true)
        self.ui.m_skillDesc:setString(getLang(descDialog, tostring(descNum)))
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
    if not self.ui.m_skillNode:isVisible(true) then
        self.ui.m_skillAllTIps:setString(getLang("164604"))
    end
end

function DragonInfoView_New:showLevelUpResultView(param)
    local view = Drequire("game.NewDragon.NewDragon_V2.DragonUpgradeSuccessView"):create(param)
    PopupViewController:call("addPopupView", view)
end

function DragonInfoView_New:onEnter()
    MyPrint("DragonInfoView_New:onEnter")
    self:refreshView()
    -- registerScriptObserver(self, self.refreshUpgrade, "msg_dragon_upgrade_view")
    registerScriptObserver(self, self.refreshView, "msg_dragon_upgrade_success")
    local function success(param)
        -- self:showLevelUpResultView(param)
        CCSafeNotificationCenter:postNotification("msg_dragon_upgrade_success")
        self:refreshView()
        if self.m_cresponseNode then
            self.m_cresponseNode:onResponse({
                self.ui.m_levelTxt2
            }, true)
        end
    end
    local handler = self:registerHandler(success)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "msg.showLevelUpSuccessView")
end

function DragonInfoView_New:onExit()
    unregisterScriptObserver(self, "msg_dragon_upgrade_success")
    -- unregisterScriptObserver(self, "msg_dragon_upgrade_view")
    CCSafeNotificationCenter:unregisterScriptObserver(self,"msg.showLevelUpSuccessView")
end

function DragonInfoView_New:onTouchBegan(x, y)
    -- if isTouchInside(self.ui.m_selectFrame1, x, y) and self.ui.m_selectFrame1:isVisible()  then
    --     self.ui.m_yesSprite1:setVisible(true)
    --     -- self.ui.m_yesSprite2:setVisible(false)
    --     self.m_type = 1
    -- elseif isTouchInside(self.ui.m_selectFrame2, x, y) and self.ui.m_selectFrame2:isVisible() then
    --     self.ui.m_yesSprite1:setVisible(false)
    --     -- self.ui.m_yesSprite2:setVisible(true)
    --     self.m_type = 0
    if isTouchInside(self.ui.m_tipBtn, x, y) and self.m_needCompose then
        self.ui.m_tipsNode:setVisible(true)
        self.m_touch = true    
    end
    return true
end

function DragonInfoView_New:onTouchMoved(x, y)
    if self.m_touch == true then 
        self.ui.m_tipsNode:setVisible(true)
    end
end

function DragonInfoView_New:onTouchEnded(x, y)
    self.ui.m_tipsNode:setVisible(false)
    self.m_touch = false
end

function DragonInfoView_New:onClickBack()
    self:call("closeSelf")
end

function DragonInfoView_New:initCResponseHandler()
    local params = {}
    params.moduleType = 2
    params.clickBtn = self.ui.m_upgradeBtn
    params.moduleType = 8
    params.requestFun = function()
        return self:onClickUpgrade()
    end
    params.canRequest = function()
        return self.ui.m_upgradeBtn:isEnabled()
    end
    self.m_cresponseNode = Drequire("game.activity.ContinuousResponse.CResponseNode"):create(self, params)
    self.ui.m_nodeCresponseParent:addChild(self.m_cresponseNode)
end

return DragonInfoView_New
