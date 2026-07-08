-- @Author:fenghaibin 
-- @Date: 2022-03-30
-- @Description: 龙技能进阶处理页面
local DragonSkillAdvancedSubView = class("DragonSkillAdvancedSubView", PopupBaseView)
local DragonSkillUtils = Drequire('game.NewDragon.DragonSkillUtils')
function DragonSkillAdvancedSubView:ctor(params)
    utils.getExtendClass( "Template_ui" ):create(self,"DragonSkillAdvancedSubView.ccbi",0,nil,true,
    {'onCloseButtonClick','onClickAdvanced','onClickSelectSkill','onAddClick'})
    self:initView(params)
    self:registerTouchFuncs()
end

function DragonSkillAdvancedSubView:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.NewDragon.DragonSkillAdvanced.DragonSkillAdvancedMgr").getInstance()
    end
    return self.m_mgrIns
end

function DragonSkillAdvancedSubView:initView(params)
    self:getMgrIns():getEvent('onAdvancedSkillBack'):add(self.onAdvancedBack,self)
    self:getMgrIns():getEvent('confirmChooseDragonSkill'):add(self.selectMaterialSkillData,self)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnAdvanced, getLang('190010'))
    self.m_data = params
    self:initAdvancedData(params)
    self:resetData()
end

function DragonSkillAdvancedSubView:initAdvancedData(params)
    local xmlData = self:getMgrIns():getLocalXmlAdvancedData()
    local info = table.find(xmlData, function(cur)
        return params.targetId and cur.targetSkill == params.targetId or cur.material == params.itemId
    end)
    if info then
        self.m_advancedData = info
        -- 目标龙技能
        LibaoCommonFunc.createItemInfoShow({type = 2,itemId = info.targetSkill}
                ,self.ui.m_skillUpNode,120,self.ui.m_nameLabel,nil,false,true)
        self.ui.m_skillUpNode:removeChildByTag(GOODS_BG_TAG)
        local quality = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", info.targetSkill, "quality"))
        DragonSkillUtils.setCircleColorBg(self.ui.m_skillUpNode, quality, 120)
        local targetDescDialog = luaXmlController:getPropByIdGroup("dragon_skill", info.targetSkill, "desc")

        local targetDescNum = DragonController:getDragonSkillDescValue(info.targetSkill, 1, true, true)
        local text = '<s 18><c dededeff>' .. getLang(targetDescDialog, '<s 18><c 84e9aaff>' .. tostring(targetDescNum) .. '<s 18><c dededeff>')
        local contentLabel = IFHyperlinkText:call("create",text,cc.size(550,0), true, false)
        contentLabel:setPositionY(75)
        self.ui.m_upNode:addChild(contentLabel)

        local targetMaxDescNum = luaXmlController:getPropByIdGroup("dragon_skill", info.targetSkill, "desc_num_max")
        local withPer = luaXmlController:getPropByIdGroup("dragon_skill", info.targetSkill, "desc_num_percent")
        if withPer and withPer == '1' then
            targetMaxDescNum = targetMaxDescNum .. '%'
        end
        self.ui.m_maxDes:setString("MAX:" .. getLang(targetDescDialog, tostring(targetMaxDescNum)))
        self.ui.m_titleTxt:setString(DragonSkillUtils.getSkillName(info.targetSkill))

        --要升级的龙技能
        local itemId = info.material
        local skillLevel = 1
        local quality = 0
        if not params.targetId then
            itemId = params.itemId
            skillLevel = params.level
            quality = params.quality
        else
            quality = atoi(luaXmlController:getPropByIdGroup("dragon_skill", itemId, "quality"))
        end
        LibaoCommonFunc.createItemInfoShow({type = 2,itemId = itemId}
                ,self.ui.m_skillBaseNode,70,self.ui.m_baseSkillName,nil,false,true)
        self.ui.m_skillBaseNode:removeChildByTag(GOODS_BG_TAG)
        DragonSkillUtils.setCircleColorBg(self.ui.m_skillBaseNode, quality, 80)
        local descDialog = luaXmlController:getPropByIdGroup("dragon_skill", itemId, "desc")
        local descNum = DragonSkillUtils.getCurShowValue(params.skillId)
        local text2 = '<s 16><c dededeff>' .. getLang(descDialog, '<s 16><c 84e9aaff>' .. tostring(descNum) .. '<s 16><c dededeff>')
        local contentLabel2 = IFHyperlinkText:call("create",text2,cc.size(250,0), true, false)
        contentLabel2:setPosition(ccp(200, -15))
        self.ui.m_itemBase:addChild(contentLabel2)

        local strenNum = info.strengNum
        local strenTbl = {}
        local curr_cp = nil
        local needNum = 0
        local item_id = ''
        if info["break"] == '1' then
            local strenTbl = string.split(strenNum,'|')
            item_id = strenTbl[1]
            needNum = atoi(strenTbl[2])
            self.ui.m_materialNode:setVisible(false)
            self.ui.m_advancedBg:setVisible(false)
        else
            local strenTbl = string.splitNSep(strenNum,';|')
            local curStrenLevel = params.targetId and 1 or params.strenLevel+1
            item_id = strenTbl[curStrenLevel][1]
            needNum = atoi(strenTbl[curStrenLevel][2])
            self:resetMaterialData()
            self.ui.m_materialNode:setVisible(self.m_advancedData.materialQLTbl[1] ~= "-1")
        end
        local curr_cp = utils.getExtendClass( "currencyComponent" ):create(nil, '3' ,item_id)
        self.m_currencyCp = curr_cp
        self.m_itemId = item_id
        self.m_needItemNum = needNum
        
        LibaoCommonFunc.createItemInfoShow({type = 0,itemId = item_id}, self.ui.m_itemNode, 70, self.ui.m_itemName,nil,false,true)
        local itemTxtSize = self.ui.m_itemName:getContentSize()
        -- self.ui.m_addNode:setPositionX(200 + itemTxtSize.width / 2 + 30)
        self.ui.m_itemNode:removeChildByTag(GOODS_BG_TAG)
        local quality = tonumber(CCCommonUtilsForLua:call("getPropByIdGroup","goods", item_id, "color"))
        DragonSkillUtils.setCircleColorBg(self.ui.m_itemNode, quality, 80)
        --品阶背景icon
        local advanced_level = CCCommonUtilsForLua:call("getPropByIdGroup","dragon_skill", info.targetSkill, "advanced_level")
         DragonSkillUtils.setAdvancedLevelBg(self.ui.m_advancedBg,advanced_level)
    end
end

function DragonSkillAdvancedSubView:resetData()
    if table.isNilOrEmpty(self.m_advancedData) or table.isNilOrEmpty(self.m_data) then
        return
    end
    local info = self.m_advancedData
    local baseData = self.m_data
    self.ui.m_btnAdvanced:setEnabled(true)

    local itemNumLimit = not self.m_currencyCp or (self.m_needItemNum > self.m_currencyCp:getNum())
    self.ui.m_itemDuihao:setVisible(not itemNumLimit)
    self.ui.m_itemChahao:setVisible(itemNumLimit)
    local itemLimitStr = table.concat({"(",self.m_currencyCp:getNum(),"/",self.m_needItemNum,")"})
    self.ui.m_itemLimit:setString(itemLimitStr)

    local canAdvanced = not itemNumLimit
    if info["break"] == '1' then
        local max_stren_level = luaXmlController:getPropByIdGroup("dragon_skill", baseData.itemId, "boost_level")
        local baseLimit = atoi(max_stren_level) > baseData.strenLevel
        self.ui.m_baseSkillDuihao:setVisible(not baseLimit)
        self.ui.m_baseSkillChahao:setVisible(baseLimit)
        local baseLimitStr = table.concat({"(",getLang('2000376'),":",baseData.strenLevel,"/",max_stren_level,")"})
        self.ui.m_baseSkillLimit:setString(baseLimitStr)
        canAdvanced = canAdvanced and not baseLimit
    else
        local baseQLStr = info.qualityAndLevel1
        local baseQLTbl = string.split(baseQLStr,';')
        local baseLimit = true
        local baseLimitStr = ''
        if baseData.targetId then
            baseLimitStr = '(0/1)'
        else
            baseLimit = atoi(baseQLTbl[1]) > baseData.quality or atoi(baseQLTbl[2]) > baseData.level
            baseLimitStr = table.concat({"(",getLang('102203'),":",baseData.level,"/",atoi(baseQLTbl[2]),")"})
        end
        self.ui.m_baseSkillLimit:setString(baseLimitStr)
        self.ui.m_baseSkillDuihao:setVisible(not baseLimit)
        self.ui.m_baseSkillChahao:setVisible(baseLimit)
        canAdvanced = canAdvanced and not baseLimit

        if self.m_materialSkillId then
            local materialSkillInfo = DragonController:call("getDragonSkillInfoByUuid", tostring(self.m_materialSkillId))
            if materialSkillInfo == nil then
                canAdvanced = false
            else
                local quality = materialSkillInfo:call("getQuality")
                local itemId = materialSkillInfo:call("getItemId")
                local strenLevel = materialSkillInfo:call("getStrenLevel")
                local skillId = materialSkillInfo:call("getUuid")
                self.ui.m_SelectSkillName:setPositionY(15)
                LibaoCommonFunc.createItemInfoShow({type = 2,itemId = itemId},self.ui.m_iconMaterial,70,self.ui.m_SelectSkillName)
                self.ui.m_iconMaterial:removeChildByTag(GOODS_BG_TAG)
                DragonSkillUtils.setCircleColorBg(self.ui.m_iconMaterial, quality, 80)

                local descDialog = luaXmlController:getPropByIdGroup("dragon_skill", itemId, "desc")
                local descNum = DragonSkillUtils.getCurShowValue(skillId)
                local text3 = '<s 16><c dededeff>' .. getLang(descDialog, '<s 16><c 84e9aaff>' .. tostring(descNum) .. '<s 16><c dededeff>')
                local contentLabel3 = IFHyperlinkText:call("create",text3,cc.size(250,0), true, false)
                contentLabel3:setPosition(ccp(200, -15))
                self.ui.m_iconMaterial:addChild(contentLabel3)
                self.ui.m_selectDuihao:setVisible(true)
                self.ui.m_selectChahao:setVisible(false)               
            end
        else
           if info.materialQLTbl[1] ~= "-1" then
                canAdvanced = false
            end
        end
    end
    self.ui.m_btnAdvanced:setEnabled(canAdvanced)
end

function DragonSkillAdvancedSubView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_touchBg, x, y) then
        self.touchType = 1
    end
    return true
end

function DragonSkillAdvancedSubView:onTouchMoved(x, y)
end

function DragonSkillAdvancedSubView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_touchBg, x, y)==false then
        self:closeSelf()
    end
end

function DragonSkillAdvancedSubView:onCloseButtonClick()
    self:closeSelf()
end

function DragonSkillAdvancedSubView:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function DragonSkillAdvancedSubView:onClickAdvanced()
    if table.isNilOrEmpty(self.m_advancedData) or table.isNilOrEmpty(self.m_data) then
        return
    end
    local function doReq(  )
        self:getMgrIns():reqAdvancedSkill(self.m_advancedData.id, self.m_data.skillId, self.m_materialSkillId)
    end
    local warningTips = getLang('52512334')
    YesNoDialog:call("showYesNoFun", warningTips, cc.CallFunc:create(doReq), getLang("confirm"), nil, getLang("cancel_btn_label"))
end

function DragonSkillAdvancedSubView:onClickSelectSkill()
    if table.isNilOrEmpty(self.m_advancedData) or table.isNilOrEmpty(self.m_data) then
        return
    end
    local params = {
        selfSkillId = self.m_data.skillId or "",
        advancedData = self.m_advancedData,
        curSelectSkillId = self.m_materialSkillId,
    }
    local view = Drequire("game.NewDragon.DragonSkillAdvanced.DragonSkillAdvancedSubSelect"):create(params)
    PopupViewController:addPopupView(view)
end

function DragonSkillAdvancedSubView:onCleanup()
    self:getMgrIns():getEvent('onAdvancedSkillBack'):remove(self.onAdvancedBack,self)
    self:getMgrIns():getEvent('confirmChooseDragonSkill'):remove(self.selectMaterialSkillData,self)
end

function DragonSkillAdvancedSubView:selectMaterialSkillData(tbl)
    if table.isNilOrEmpty(tbl) then
        return
    end
    self.m_materialSkillId = tbl.skillId
    self:resetMaterialData()
    self:resetData()
end

function DragonSkillAdvancedSubView:resetMaterialData()
    self.ui.m_selectDuihao:setVisible(false)
    self.ui.m_selectChahao:setVisible(true)
    self.ui.m_SelectSkillName:setPositionY(0)
    
    local dialog = {"52512369","52512663"}
    local materialAdvancedLv = tonumber(self.m_advancedData.advanced_level) or 0
    self.ui.m_SelectSkillName:setString(getLang(dialog[materialAdvancedLv + 1]))
    self.ui.m_SelectSkillDesc:setString('')
    self.ui.m_selectSkillLimit:setString('')
    self.ui.m_iconMaterial:removeAllChildren()
end

function DragonSkillAdvancedSubView:onAdvancedBack(tbl)
    local ownerId = tbl.petdragonSkillList[1].ownerId
    if not string.isNilOrEmpty(ownerId) then
        local dragonInfo = DragonController:call("getDragonInfoByDragonBaseId", ownerId)
        local dragonUuid = dragonInfo:call("getUuid")
        if tbl.skillInfo then
            DragonController:call("refreshDragonSkillByUuid", dragonUuid, tbl.skillInfo)
        end
    end
    local skillUuid = tbl.petdragonSkillList[1].uuid
    local skillInfo = DragonController:call("getDragonSkillInfoByUuid", skillUuid)
    if skillInfo then
        LuaController:flyHint("", "", getLang("52512319",skillInfo:call("getName")))
        self:playBuyEffect()
    end
end

function DragonSkillAdvancedSubView:playBuyEffect()
    if not self.ui.m_sprBG then
        self:hideEffect()
        return
    end
    self.ui.m_sprBG:setVisible(false)
    local centrePos = cc.p(self.ui.m_sprBG:getPosition())
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
        self.ui.m_iconUpBase:runAction(cc.Sequence:create(cc.ScaleTo:create(1.4, 1 * 1.9), nil))
    else 
        self.ui.m_iconUpBase:runAction(cc.Sequence:create(cc.ScaleTo:create(1.4, 1), nil))
    end
    self.ui.m_iconUpBase:runAction(cc.Sequence:create(cc.EaseExponentialOut:create(cc.MoveTo:create(1, centrePos)),nil))
    self.ui.m_iconUpBase:runAction(cc.Sequence:create(cc.DelayTime:create(0.8),cc.CallFunc:create(function() self:showEffect() end), nil))
    self.ui.m_iconUpBase:runAction(cc.Sequence:create(cc.DelayTime:create(2.5),cc.CallFunc:create(function() self:flyIcon() end), nil))
end

function DragonSkillAdvancedSubView:showEffect()
    SoundController:call("sharedSound"):call("playEffects", Music_Sfx_UI_secret)
    local centrePos = cc.p(self.ui.m_sprBG:getPosition())
    for i = 1, 7, 1 do
        local particle = ParticleController:call("createParticle", "MallBag_" .. i)
        particle:setPosition(centrePos)
        self.ui.m_sprBG:getParent():addChild(particle, self.ui.m_iconUpBase:getZOrder()-1)
    end
end

function DragonSkillAdvancedSubView:flyIcon()
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
        self.ui.m_iconUpBase:runAction(cc.Sequence:create(cc.ScaleTo:create(0.6, 0.4 * 1.9), nil))
    else 
        self.ui.m_iconUpBase:runAction(cc.Sequence:create(cc.ScaleTo:create(0.6, 0.4), nil))
    end
    local endPos = ccp(-220,250)
    self.ui.m_iconUpBase:runAction(cc.Sequence:create(cc.EaseExponentialOut:create(cc.MoveTo:create(0.6, endPos)),cc.CallFunc:create(function() self:hideEffect() end), nil))
end

function DragonSkillAdvancedSubView:hideEffect()
    PopupViewController:call("removeLevel4PopupView")
end

function DragonSkillAdvancedSubView:onAddClick(pSender, event)
    if utils.delayClickBtn( pSender, 0.5 ) then
        return
    end
    if not string.isNilOrEmpty(self.m_itemId) then
        local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.m_itemId)
        if view then
            PopupViewController:addPopupView(view)
        end
    end
end

function DragonSkillAdvancedSubView:onEnter(  )
    registerScriptObserver(self, self.resetData, PAYMENT_COMMAND_RETURN)
end

function DragonSkillAdvancedSubView:onExit(  )
	unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

return DragonSkillAdvancedSubView
