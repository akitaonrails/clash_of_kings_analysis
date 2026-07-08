

local CrownMainViewEx = class("CrownMainViewEx", 
    function (  )
        return PopupBaseView:call("create")
    end
)

gtblStandardClr = {
    gray1=cc.c3b(222, 222, 222),
    gray2=cc.c3b(147, 147, 147),
    yellow1=cc.c3b(236, 220, 170)
}

local particleTable1 = 
{
    {name = "HG_LevelUp_1_1", pos = cc.p(0, 120)},
    {name = "HG_LevelUp_1_2", pos = cc.p(0, 50)},
}

local particleTable2 = 
{
    {name = "HG_LevelUp_1_3", pos = cc.p(0, 43)},
    {name = "HG_LevelUp_2_5", pos = cc.p(0, 53)},
    {name = "HG_LevelUp_2_4", pos = cc.p(0, 63)},
    {name = "HG_LevelUp_2_3", pos = cc.p(0, 110)},
    {name = "HG_LevelUp_2_2", pos = cc.p(0, 110)},
    {name = "HG_LevelUp_1_1", pos = cc.p(0, 120)},
    {name = "HG_LevelUp_2_1", pos = cc.p(0, 180)},

    {name = "HG_LevelUp_1_1", pos = cc.p(-80, 120)},
    {name = "HG_LevelUp_1_1", pos = cc.p(80, 120)},
}

local particleTable3 = 
{
    {name = "HG_LevelUp_3_1", pos = cc.p(0, 60)},
    {name = "HG_LevelUp_3_2", pos = cc.p(0, 50)},
}

local UpType = 
{
    unknow = -1,
    shengji = 0,
    jinjie = 1
}


function CrownMainViewEx:create(idx)
    local ret = CrownMainViewEx.new()
    if ret:initView(idx) == false then
      return nil
    end
    return ret
end

function CrownMainViewEx:initView(idx)
    dump("CrownMainViewEx:initView+++")
    if (self:init(true, 0) == false) then
        return false
    end
    
    self:setHDPanelFlag(true)
    self.crownManager = require("game.crown.CrownManager")
    self.crownManager.tblUpNodes = nil
    CCLoadSprite:call("doResourceByCommonIndex", 105, true)
    CCLoadSprite:call("doResourceByCommonIndex", 209, true)
    
    local proxy = cc.CCBProxy:create()
    local ccbiUrl = "CrownMainViewEx.ccbi"
    local tmpCCB = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(tmpCCB)
    self:setContentSize(tmpCCB:getContentSize())
    self:call("setModelLayerOpacity",100)

    self:changeBGHeight(self.m_buildBG)
    local extH = self:getExtendHeight()
    self.m_bottomNode:setPositionY(self.m_bottomNode:getPositionY()-extH)
    self.m_propListNode:setContentSize(cc.size(self.m_propListNode:getContentSize().width, self.m_propListNode:getContentSize().height+extH))

    local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(self.m_propListNode:getContentSize())
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(1)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.m_propListNode:addChild(scrollView)
    self.m_scrollView = scrollView
    self.m_sel1Btn:setVisible(false)
    self.m_sel1Btn:setTouchEnabled(false)
    self.m_sel2Btn:setVisible(false)
    self.m_sel2Btn:setTouchEnabled(false)

    LuaScriptGuideController:getInstance():addUI("ArtifactData_INF_1", self.m_upBtn)

    if not CCCommonUtilsForLua:isFunOpenByKey("imperial_crown_polish_on")  then
        self.m_tipBtn:setVisible(false)
    end

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)

    local function onNodeEvent( event )
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self:updateView(idx)
    self:updateSkillRedPoint(idx)
    self.m_equipLabel:setString(getLang("5600024"))
    CCCommonUtilsForLua:setButtonTitle(self.m_btnActive, getLang("5600167"))
    CCCommonUtilsForLua:setButtonTitle(self.m_btnUnlock, getLang("5600250"))

    local params = {}
    params.parNode = self.m_nodeShengJiPar
    params.isClearBeforeAdd = true
    params.tblParticles = {"sp_shengji"}
    params.tblPositions= {cc.p(5,0)}
    createParticles(params)
    if CCCommonUtilsForLua:isIosAndroidPad() then 
        self.m_nodeTopTitle:setPositionY(5)
    end
    if CCCommonUtilsForLua:call("checkBeIphoneX") then
        self.m_nodeBottomNew:setPositionY(self.m_nodeBottomNew:getPositionY() + Cocos_iPhoneXBottomSpace)
    end
    return true
end

function CrownMainViewEx:addPropTitle(propTitle, curY)
    local clr = cc.c3b(151,132,97)
    local title1 = cc.Label:createWithSystemFont(getLang("5600225"), "Helvetica", 20, cc.size(0,0))
    title1:setColor(clr)
    title1:setAnchorPoint(cc.p(0, 0))
    title1:setPosition(ccp(20, curY))
    self.m_scrollView:addChild(title1)

    local title2 = cc.Label:createWithSystemFont(getLang("5600168"), "Helvetica", 20, cc.size(0,0))
    title2:setColor(clr)
    title2:setAnchorPoint(cc.p(0, 0))
    title2:setPosition(ccp(340, curY))
    self.m_scrollView:addChild(title2)

    local title3 = cc.Label:createWithSystemFont(getLang("683037"), "Helvetica", 20, cc.size(0,0))
    title3:setColor(clr)
    title3:setAnchorPoint(cc.p(1, 0))
    local size = title3:getContentSize()
    title3:setPosition(ccp(580 - size.width, curY))
    self.m_scrollView:addChild(title3)

    local curState = self.crownManager.crown_list[self.m_idx].state
    if curState == self.crownManager.crownState_notActive then 
        local title4 = cc.Label:createWithSystemFont("("..getLang("52237461")..")", "Helvetica", 18, cc.size(0,0))
        title4:setColor(cc.c3b(147, 147, 147))
        title4:setAnchorPoint(cc.p(0, 0))
        title4:setPosition(ccp(340, curY-25))
        self.m_scrollView:addChild(title4)
    end
end

function CrownMainViewEx:addSamllCrown(idx)
    local sourceData = self.crownManager.getCrownSamllCellData(3)
    local crownData = sourceData[idx]
    if crownData then 
        self.m_nodeSmallCrown:removeAllChildren()
        self.m_nodeSmallCrownPar:removeAllChildren()
        local node = Drequire("game.crown.CrownSmallCell"):create()
        if node then 
            node:refreshCell(crownData)
            node:ignoreAnchorPointForPosition(false)
            node:setAnchorPoint(0.5,0.5)
            self.m_nodeSmallCrown:addChild(node)

            local params = {}
            params.parNode = self.m_nodeSmallCrownPar
            params.isClearBeforeAdd = true
            params.tblParticles = {"sp_lizi1"}
            createParticles(params)
        end
    end
end

function CrownMainViewEx:isJinJie()
    local bJinJie = false
    local upper_limit = self.crownManager.getCrownUpperLimitByClassAndId(self.crownManager.crown_list[self.m_idx].class, self.crownManager.crown_list[self.m_idx].crownId)
    if tostring(self.crownManager.crown_list[self.m_idx].lv) == upper_limit then --class is full
        local nextClassStr = ""
        local curCrown = self.crownManager.crown_list[self.m_idx]
        nextClassStr = self.crownManager.getCrownDesc(curCrown.class, curCrown.subClass+1, curCrown.crownId)
        if nextClassStr=="" then 
            nextClassStr = self.crownManager.getCrownDesc(curCrown.class+1, 1, curCrown.crownId)
        end
        if nextClassStr ~= "" then
            bJinJie = true
        end
    end
    dump(bJinJie,"isJinJie+++")
    return bJinJie
end

function CrownMainViewEx:addRotAni()
    dump(bJinJie,"CrownMainViewEx:addRotAni+++")
    if self:isJinJie() or self:isMaxMax() then 
        if not self.isRotAniAdded then 
            self.isRotAniAdded = true
            local rotateAction = cc.RotateTo:create(20, 720)
            local rotateForever = cc.RepeatForever:create(rotateAction)
            self.m_sprRing2:runAction(rotateForever)
            local fadeout = cc.FadeOut:create(0.5)
            local fadein = cc.FadeIn:create(0.5)
            local seq = cc.Sequence:create(fadeout, fadein, nil)
            self.m_sprRing1:runAction(cc.RepeatForever:create(seq))
        end
    else
        self.isRotAniAdded = false
        self.m_sprRing1:stopAllActions()
        self.m_sprRing2:stopAllActions()
    end
end

function CrownMainViewEx:onClickActive()
    local params = {}
    params.crownId = self.crownManager.crown_list[self.m_idx].crownId
    local view = Drequire("game.crown.CrownActiveAckView"):create(params)
    if view then
        PopupViewController:addPopupView(view)
    end
end

function CrownMainViewEx:onClickUnlock()
    local sourceData = self.crownManager.getCrownSamllCellData(4)
    local view = Drequire("game.crown.CrownUnlockView"):create(sourceData[self.m_idx])
    self.crownManager.unlockFrom=2
    PopupViewController:addPopupView(view)
end

function CrownMainViewEx:updateView(idx)
    if idx == nil then 
        idx = self.m_idx
    end
    self.m_idx = idx
    self:addRotAni()
    self:addSamllCrown(idx)
    local crownData = self.crownManager.crown_list[self.m_idx]
    local nameDialog = self.crownManager.getCrownNameByClassAndId(crownData.class, crownData.crownId)
    local nameStr = getLang(nameDialog)
    self.m_nameLabel:setString(nameStr)

    local baseData = CCCommonUtilsForLua:getPropDictByIdGroup("imperial_crown_base", crownData.crownId)
    self.m_effectLabel:setString(getLang(baseData.effect_dialog))
    if baseData.effect_pic and baseData.effect_pic ~= "" then
        self.m_effectSprite:setSpriteFrame(CCLoadSprite:call("loadResource", baseData.effect_pic))
    end

    local skillData = crownData.skills
    self.m_equipNode:setVisible(skillData and #skillData > 0)
    local pic = CCCommonUtilsForLua:getPropById(crownData.crownId, "pic")
    local picSF = CCLoadSprite:call("getSF", pic..".png")
    if not picSF then 
        pic = "PG_upPic"
    end
    local crownAd = CCLoadSprite:call("createSprite",  pic .. ".png")

    crownAd:setAnchorPoint(ccp(0.5,0))
    if crownAd:getContentSize().width > 320 then
        self.m_adNode:removeAllChildren()
        self.m_adNode:addChild(crownAd)
    else
        CCLoadSprite:call("doResourceByCommonIndex", 8, true)
    end
    
    self:updateProgress()
    self:updateRedPoint()
    if not self.isAutoDelayUpdateView then 
        self:delayUpdateView()
    end

    if self.crownManager.isFirstTimeOpenCrownMainView then 
        self.crownManager.isFirstTimeOpenCrownMainView = false
        fadeInAllNodes(self.m_bottomNode, 0.3)
        fadeInAllNodes(self.m_nodeProDengJi, 0.3)
        fadeInAllNodes(self.m_nodeProPingJie, 0.3)
        fadeInAllNodes(self.m_scrollView, 0.3)
        local scaleTo1 = cc.ScaleTo:create(0, 1.3, 1.3)
        local scaleTo2 = cc.ScaleTo:create(0.3, 1, 1)
        local seq = cc.Sequence:create(scaleTo1, scaleTo2)
        self.m_scrollView:runAction(seq)

        local move1 = cc.MoveBy:create(0.3, cc.p(0, 50))
        local move2 = cc.MoveBy:create(0.3, cc.p(0, -50))
        local seq2 = cc.Sequence:create(move1, move2)
        self.m_nodeTopTitle:runAction(seq2)
        fadeInAllNodes(self.m_nodeTopTitle, 0.3)
    end
end

function CrownMainViewEx:updateSkillRedPoint(idx)
    self.m_sprRedPtSkill:setVisible(self.crownManager.chkAllCanUpSkill(idx or self.m_idx))
end

function CrownMainViewEx:updateRedPoint( )
    self.m_sprRedPoint:setVisible(self.crownManager.hasRedPoint(self.crownManager.crown_list[self.m_idx].crownId))
end

function CrownMainViewEx:showMaxInfo( )
    self.m_maxMsgLabel:setString(getLang("5600236"))
    self.m_upBtn:setEnabled(false)
    self.m_nodeProPingJie:setVisible(false)
    self.m_nodeProDengJi:setVisible(true)
    self.m_nodeShengJiPar:setVisible(false)
    self.m_parNode3:setVisible(false)
    self.m_nodeConsume:setVisible(false)
    local curCrown = self.crownManager.crown_list[self.m_idx]
    self.m_labelProName:setString(getLang("5600259")..":")
    local curCrown = self.crownManager.crown_list[self.m_idx]
    local lower_limit = self.crownManager.getCrownLowerLimitByClassAndId(self.crownManager.crown_list[self.m_idx].class, self.crownManager.crown_list[self.m_idx].crownId)
    local curLv = self.crownManager.crown_list[self.m_idx].lv-tonumber(lower_limit)
    self.m_labelCurPro:setString(getLang("5600263", tostring(curLv), tostring(curCrown.class)))
    self.m_levelBar:setScaleX(1)
    self.m_freeMsgLabel:setVisible(false)
    self.m_tipBtn:setVisible(false)
end 

function CrownMainViewEx:updateBottomInfo( )
    self.m_upBtn:setEnabled(true)
    self.m_parNode3:setVisible(true)
    self.m_nodeConsume:setVisible(true)
    local labelClr = gtblStandardClr.gray2
    local curState = self.crownManager.crown_list[self.m_idx].state
    if curState == self.crownManager.crownState_active then 
        labelClr = gtblStandardClr.yellow1
        self.m_activateLabel:setString(getLang("5600221"))
        CCCommonUtilsForLua:call("setSpriteGray", self.m_actBg, false)
    elseif curState == self.crownManager.crownState_notActive then
        self.m_activateLabel:setString(getLang("5600222"))
        CCCommonUtilsForLua:call("setSpriteGray", self.m_actBg, true)
    else
        self.m_activateLabel:setString(getLang("5600250"))
        self.m_upBtn:setEnabled(false)
        CCCommonUtilsForLua:call("setSpriteGray", self.m_actBg, true)
    end
    self.m_activateLabel:setColor(labelClr)
    self.m_btnActive:setVisible(curState == self.crownManager.crownState_notActive)
    self.m_btnUnlock:setVisible(curState == self.crownManager.crownState_notHave)
    if self:isMaxMax() then 
        self:showMaxInfo()
    end
end

function CrownMainViewEx:isMaxMax( )
    return self.crownManager.crown_list[self.m_idx].isMax == "1"
end

function CrownMainViewEx:delayUpdateView( )
    dump("CrownMainViewEx:delayUpdateView+++")
    self.m_scrollView:getContainer():removeAllChildren()
    CCCommonUtilsForLua:setButtonTitle(self.m_upBtn, getLang("5600004"))
    self.m_maxMsgLabel:setString("")

    local curY = 0
    local desc = ""
    local values = ""
    local propTitle = ""
    local goods = ""
    local bJinJie = false --jinjie is subclass
    local upper_limit = self.crownManager.getCrownUpperLimitByClassAndId(self.crownManager.crown_list[self.m_idx].class, self.crownManager.crown_list[self.m_idx].crownId)
    self.m_propLabel:setString(getLang("5600260"))
    if tostring(self.crownManager.crown_list[self.m_idx].lv) == upper_limit then --class is full
        local nextClassStr = ""
        local curCrown = self.crownManager.crown_list[self.m_idx]
        dump(curCrown,"1111112")
        nextClassStr = self.crownManager.getCrownDesc(curCrown.class, curCrown.subClass+1, curCrown.crownId)
        if nextClassStr=="" then 
            nextClassStr = self.crownManager.getCrownDesc(curCrown.class+1, 1, curCrown.crownId)
        end
        
        if nextClassStr ~= "" then
            bJinJie = true
            local tblNextLvParams = {}
            self.m_propLabel:setString(getLang("5600261"))
            local classDesc = ""
            local classValues = ""
            desc = self.crownManager.crown_list[self.m_idx].desc
            values = self.crownManager.crown_list[self.m_idx].value
            CCCommonUtilsForLua:setButtonTitle(self.m_upBtn, getLang("5600013"))

            local nClassDesc = ""
            local nClassValues = ""
            goods = curCrown.goodsJinJie
            classDesc = self.crownManager.getCrownDesc(curCrown.class, curCrown.subClass, curCrown.crownId)
            classValues = self.crownManager.getCrownValue(curCrown.class,curCrown.subClass, curCrown.crownId)
            nClassDesc = self.crownManager.getCrownDesc(curCrown.class, curCrown.subClass+1, curCrown.crownId)
            if nClassDesc == "" then 
                nClassDesc = self.crownManager.getCrownDesc(curCrown.class+1, 1, curCrown.crownId)
            end
            nClassValues = self.crownManager.getCrownValue(curCrown.class, curCrown.subClass+1, curCrown.crownId)
            if nClassValues == "" then 
                nClassValues = self.crownManager.getCrownValue(curCrown.class+1, 1, curCrown.crownId)
            end
            
            if nClassDesc and nClassDesc ~= "" then
                local changeDesc = nClassDesc
                local changeValues = nClassValues
                local curDesc = classDesc
                local curValues = classValues
                propTitle = "5600226"
                local changeDesVec = string.split(changeDesc, "|")
                local changeValVec = string.split(changeValues, "|")
                local curDesVec = string.split(curDesc, "|")
                local curValVec = string.split(curValues, "|")
                local endMsgValue = ""
                local endDes = ""
                local endVal = ""
                if #changeDesVec == #changeValVec then
                    for i=1,#curDesVec do
                        local msg1 = curDesVec[i]
                        local bhave = true
                        for j=1,#changeDesVec do
                            if changeDesVec[j] == msg1 then
                                if curValVec[i] ~= changeValVec[j] then
                                    endMsgValue = endMsgValue.."|"..changeValVec[j]
                                    endDes = endDes.."|"..msg1
                                    endVal = endVal.."|"..curValVec[i]
                                end
                                bhave = false
                                break
                            end
                        end
                        if bhave then
                            endMsgValue = endMsgValue.."|0"
                            endDes = endDes.."|"..msg1
                            endVal = endVal.."|"..curValVec[i]
                        end
                    end
                    for i=1,#changeDesVec do
                        local msg1 = changeDesVec[i]
                        local bhave = true
                        for j=1,#curDesVec do
                            if curDesVec[j] == msg1 then
                                bhave = false
                                break
                            end
                        end
                        if bhave then
                            endDes = endDes.."|"..msg1
                            endVal = endVal.."|0"
                            endMsgValue = endMsgValue.."|"..changeValVec[i]
                        end
                    end
                    local strValue = string.sub(endMsgValue, 2,string.len(endMsgValue))
                    local strValue1 = string.sub(endDes, 2,string.len(endDes))
                    local strValue2 = string.sub(endVal, 2,string.len(endVal))
                    endMsgValue = strValue
                    endDes = strValue1
                    endVal = strValue2

                    if endMsgValue ~= "" then --显示下一等级属性
                        tblNextLvParams.isEmpty = false
                        tblNextLvParams.endDes = endDes 
                        tblNextLvParams.endVal = endVal 
                        tblNextLvParams.strValue = strValue 
                    end
                end
            end
            
            if desc ~="" and classDesc ~= "" then
                desc = desc.."|"..classDesc
                values = values.."|"..classValues
            end
            propTitle = "5600225"
            if desc ~= "" then --当前属性
                local propNode1 = self.crownManager.makeEffectMsgNodeEx(desc, values, self.m_idx, tblNextLvParams)
                propNode1:setPosition(ccp(0,curY))
                self.m_scrollView:addChild(propNode1)
                curY = curY + propNode1:getContentSize().height
                self:addPropTitle(propTitle, curY)
                curY = curY + 30
            end
            self:onShowParticle5()
        end
    end --end of class is full
    
    local curCrown = self.crownManager.crown_list[self.m_idx]
    if bJinJie then 
        self.m_labelProName:setString(getLang("5600259")..":")
        self.m_labelCurPro:setString(getLang("5600262", tostring(curCrown.subClass)))
        self.m_labelProperty:setString(getLang("5600247"))
    else
        local lower_limit = self.crownManager.getCrownLowerLimitByClassAndId(self.crownManager.crown_list[self.m_idx].class, self.crownManager.crown_list[self.m_idx].crownId)
        local curLv = self.crownManager.crown_list[self.m_idx].lv-tonumber(lower_limit) 
        self.m_labelProName:setString(getLang("5600258")..":")
        self.m_labelCurPro:setString(getLang("5600263", tostring(curLv), tostring(curCrown.class)))
        self.m_labelProperty:setString(getLang("5600246"))
    end

    if bJinJie==false then 
        dump("is up class+++")
        local curCrown = self.crownManager.crown_list[self.m_idx]
        desc = self.crownManager.getCrownDesc(curCrown.class, curCrown.subClass, curCrown.crownId)
        values = self.crownManager.getCrownValue(curCrown.class, curCrown.subClass, curCrown.crownId)
        local classDesc = desc
        local classValues = values
        changeDesc = ""
        changeValues = ""
        propTitle = ""
        desc = self.crownManager.crown_list[self.m_idx].desc
        values = self.crownManager.crown_list[self.m_idx].value

        local tblNextLvParams = {}
        if self.crownManager.crown_list[self.m_idx].nextLvDesc then
            changeDesc = self.crownManager.crown_list[self.m_idx].nextLvDesc
            changeValues = self.crownManager.crown_list[self.m_idx].nextLvValue
            local curDesc = desc
            local curValues = values
            propTitle = "5600226"
            goods = self.crownManager.crown_list[self.m_idx].goods
            local changeDesVec = string.split(changeDesc, "|")
            local changeValVec = string.split(changeValues, "|")
            local curDesVec = string.split(curDesc, "|")
            local curValVec = string.split(curValues, "|")
            local endMsgValue = ""
            local endDes = ""
            local endVal = ""
            if #changeDesVec == #changeValVec then
                for i=1,#curDesVec do
                    local msg1 = curDesVec[i]
                    local bhave = true
                    for j=1,#changeDesVec do
                        if changeDesVec[j] == msg1 then
                            if curValVec[i] ~= changeValVec[j] then
                                endMsgValue = endMsgValue.."|"..changeValVec[j]
                                endDes = endDes.."|"..msg1
                                endVal = endVal.."|"..curValVec[i]
                            end
                            bhave = false
                            break
                        end
                    end
                    if bhave then
                        endDes = endDes.."|"..msg1
                        endVal = endVal.."|"..curValVec[i]
                    end
                end
                for i=1,#changeDesVec do
                    local msg1 = changeDesVec[i]
                    local bhave = true
                    for j=1,#curDesVec do
                        if curDesVec[j] == msg1 then
                            bhave = false
                            break
                        end
                    end
                    if bhave then
                        endDes = endDes.."|"..msg1
                        endVal = endVal.."|0"
                        endMsgValue = endMsgValue.."|"..changeValVec[i]
                    end
                end
                local strValue = string.sub(endMsgValue, 2,string.len(endMsgValue))
                local strValue1 = string.sub(endDes, 2,string.len(endDes))
                local strValue2 = string.sub(endVal, 2,string.len(endVal))
                endMsgValue = strValue
                endDes = strValue1
                endVal = strValue2

                if endMsgValue ~= "" then --下一等级属性
                    tblNextLvParams.isEmpty = false
                    tblNextLvParams.endDes = endDes 
                    tblNextLvParams.endVal = endVal 
                    tblNextLvParams.strValue = strValue 
                end
            end
        end

        if desc ~="" and classDesc ~= "" then
            desc = desc.."|"..classDesc
            values = values.."|"..classValues
        end
        propTitle = "5600225"
        if desc ~= "" then --当前等级属性
            local propNode1 = self.crownManager.makeEffectMsgNodeEx(desc, values, self.m_idx, tblNextLvParams)
            propNode1:setPosition(ccp(0,curY))
            self.m_scrollView:addChild(propNode1)
            curY = curY + propNode1:getContentSize().height
            self:addPropTitle(propTitle, curY)
            curY = curY + 30
        end
    end
    
    local contentSize = self.m_propListNode:getContentSize()
    self.m_scrollView:setContentSize(cc.size(contentSize.width, curY))
    local viewSize = self.m_scrollView:getViewSize()
    if curY < viewSize.height then
        self.m_scrollView:setTouchEnabled(true)
    else
        self.m_scrollView:setTouchEnabled(true)
    end
    self.m_scrollView:setContentOffset(CCPoint(0, viewSize.height - curY))

    self.toolEnough = true
    local itemNum = 1
    if goods ~= "" then
        local goodsTab = string.split(goods, ";")
        if #goodsTab >= 2 then
            local itemId = goodsTab[1]
            itemNum = goodsTab[2]
            CCCommonUtilsForLua:call("createGoodsIcon", tonumber(itemId), self.m_iconNode, CCSizeMake(35, 35))
            local bg = self.m_iconNode:getChildByTag(100)
            if bg then 
                bg:removeFromParent()
            end
            self.m_good_itemId = itemId
            self.m_good_need = tonumber(itemNum)
        end
    end
    setLabelReduce(self.m_priceLabel, 0)
    self.m_freeMsgLabel:setString("")
    self.m_priceLabel:setString(tostring(itemNum))

    if not bJinJie then
        local reduce_item_pre = self.crownManager.crown_list[self.m_idx].reduce_item_pre
        local reduceItemCount = self.crownManager.crown_list[self.m_idx].reduceItemCount
        local lastNum = math.floor(itemNum*(1-reduce_item_pre/100))
        if tonumber(reduceItemCount) <= 0 then
            self.m_freeMsgLabel:setString("")
        else
            self.m_freeMsgLabel:setString(getLang("5600241", tostring(reduceItemCount)))
            self.m_good_need = lastNum
            local params = {}
            params.lbl=self.m_priceLabel
            params.showType=1
            params.value=CC_CMDITOA(lastNum)
            params.isEnough=true
            params.txtClr=cc.c3b(132,233,170)
            params.fontSize = 18
            setLabelReduceX(params)
        end
    end

    dump(self.m_good_itemId, "self.m_good_itemId+++")
    local tinfo = ToolController:call("getToolInfoForLua", tonumber(self.m_good_itemId))
    if tinfo then
        local count = tinfo:call("getCNT")
        self.m_iconNumLabel:setString(tostring(count).."/")
        if count < tonumber(self.m_good_need) then
            self.toolEnough = false
        end
    end
    self:updateBottomInfo()
end

function CrownMainViewEx:updateProgress()
    dump("CrownMainViewEx:updateProgress+++")
    local bJinJie = self:isJinJie()
    if self:isMaxMax() then 
        bJinJie = false 
    end
    if bJinJie then 
        if self.currentUpType == UpType.shengji then 
            local delayTime = cc.DelayTime:create(1.1)
            local callfun = cc.CallFunc:create(function()
                self.m_nodeProDengJi:setVisible(not bJinJie)
                self.m_nodeProPingJie:setVisible(bJinJie)
                self.currentUpType=UpType.shengji
                self:updateProJinJie()
            end)
            local callfun2 = cc.CallFunc:create(function()
                    self.currentUpType = UpType.unknow
                end)
            self:updateProShenJi()
            self:runAction(cc.Sequence:create(delayTime, callfun, callfun2))
        else
            self.m_nodeProDengJi:setVisible(not bJinJie)
            self.m_nodeProPingJie:setVisible(bJinJie)
            self:updateProJinJie()
        end
    else
        self.m_nodeProPingJie:setVisible(bJinJie)
        self:updateProShenJi()
        self.m_nodeProDengJi:setVisible(not bJinJie)
        if self.m_nodeProDengJi:getOpacity() ~= 255 then 
            -- fadeInAllNodes(self.m_nodeProDengJi,0)
            self.m_nodeProDengJi:setVisible(true)
            self.m_nodeProDengJi:setOpacity(255)
            local childTable = self.m_nodeProDengJi:getChildren()
            if #childTable > 0 then 
                for i = 1, #childTable do
                    local child = childTable[i]
                    if child then 
                        child:setOpacity(255)
        
                        local subchildTable = child:getChildren()
                        for _, subchild in ipairs(subchildTable) do
                            subchild:setOpacity(255)
                        end
                    end
                end
            end
        end
    end

    self.isAutoDelayUpdateView = false
    local delayTime = 0.1
    if self.crownManager.tblUpNodes and #self.crownManager.tblUpNodes > 0 then 
        table.sort( self.crownManager.tblUpNodes, function(a,b)
            return a:getPositionY() > b:getPositionY()
        end )
        if self.crownManager.tblUpNodes then 
            self.isAutoDelayUpdateView = true
            for k,node in pairs(self.crownManager.tblUpNodes) do 
                if node then 
                    local function callback()
                        local params = {}
                        params.parNode = node
                        params.isClearBeforeAdd = true
                        params.tblParticles = {"sp_Extraction_4"}
                        params.tblPositions= {cc.p(0,10)}
                        createParticles(params)
                    end
                    local function callback2()
                        self:delayUpdateView()
                    end
                    if k == #self.crownManager.tblUpNodes then 
                        local sequence = cc.Sequence:create(cc.DelayTime:create(delayTime), cc.CallFunc:create(callback), cc.DelayTime:create(0.8), cc.CallFunc:create(callback2))
                        node:runAction(sequence)
                    else
                        local sequence = cc.Sequence:create(cc.DelayTime:create(delayTime), cc.CallFunc:create(callback))
                        node:runAction(sequence)
                    end
                    delayTime = delayTime + 0.2
                end
            end
        end 
    end
    self.ignoreSubClass = false
    self.currentUpType = UpType.unknow
end

function CrownMainViewEx:updateProShenJi()
    local lower_limit = self.crownManager.getCrownLowerLimitByClassAndId(self.crownManager.crown_list[self.m_idx].class, self.crownManager.crown_list[self.m_idx].crownId)
    local upper_limit = self.crownManager.getCrownUpperLimitByClassAndId(self.crownManager.crown_list[self.m_idx].class, self.crownManager.crown_list[self.m_idx].crownId)
    local lastLv = tonumber(upper_limit) - self.crownManager.crown_list[self.m_idx].lv
    local proValue = 1 - lastLv/(tonumber(upper_limit)-tonumber(lower_limit))
    local curClass = self.crownManager.crown_list[self.m_idx].lv-tonumber(lower_limit)

    if self.bPlay == 1 then
        if math.abs(proValue - self.m_levelBar:getScaleX()) < 0.001 then 
            self.m_levelBar:setScaleX(proValue)
            self.bPlay = 0
        else
            self.bPlay = 2
            local scaleTo1 = cc.ScaleTo:create(0.5, proValue, 1)
            local posxTo = 0
            local node = self["m_nodeProShenJi"..curClass]
            if node then
                posxTo = node:getPositionX()
            end
            local moveto = cc.MoveTo:create(0.5, ccp(posxTo,self.m_nodeShengJiPar:getPositionY()))
            local function callback1()
                self.bPlay = 0
            end 
            local fun1 = cc.CallFunc:create(callback1)
            local seq = cc.Sequence:create(scaleTo1, fun1)
            self.m_levelBar:runAction(seq)
            self.m_nodeShengJiPar:runAction(moveto)
        end 
    else
        self.m_levelBar:setScaleX(proValue)
        local posx = 0
        local node = self["m_nodeProShenJi"..curClass]
        if node then 
            posx = node:getPositionX()
        end
        self.m_nodeShengJiPar:setPositionX(posx)
    end 
    self.lastClass = self.crownManager.crown_list[self.m_idx].lv-tonumber(lower_limit)
    self.classMax = (tonumber(upper_limit)-tonumber(lower_limit))
    dump(self.lastClass,"self.lastClass+++")
    dump(self.classMax,"self.classMax+++")
end

function CrownMainViewEx:updateProJinJie()
    if self.currentUpType == UpType.shengji then 
        fadeOutAllNodes(self.m_nodeProDengJi,0.5)
        fadeInAllNodes(self.m_nodeProPingJie,1.5)

        local sc1 = cc.ScaleTo:create(0.2, 1.6)
        local sc2 = cc.ScaleTo:create(0.1, 1.0)
        local seq1 = cc.Sequence:create(sc1, sc2, nil)
        self.m_nodeSmallCrown:runAction(seq1)

        local move1 = cc.MoveBy:create(0.2, cc.p(0, -50))
        local move2 = cc.MoveBy:create(0.2, cc.p(0, 50))
        local seq2 = cc.Sequence:create(move1, move2)
        self.m_nodeBottomNew:runAction(seq2)
        fadeInAllNodes(self.m_nodeBottomNew,2)
    end
    
    local subClassCur = tonumber(self.crownManager.crown_list[self.m_idx].subClass)
    local subClassMax = tonumber(self.crownManager.crown_list[self.m_idx].totalSubClass)
    if self.lastSubClass and (not self.ignoreSubClass) then 
        for k=self.lastSubClass+1,subClassCur do 
            local mainNode = self["m_sprPinJie"..k]
            local params = {}
            params.isCreateNewParNode = true
            params.tblParticles = {"sp_1","sp_2"}
            params.tblPositions= {cc.p(25,25),cc.p(25,25),cc.p(25,25)}
            local newNode = createParticles(params)
            mainNode:addChild(newNode)
            mainNode:setVisible(true)
        end   
    end

    for k=1,subClassCur do 
        local mainNode = self["m_sprPinJie"..k]
        mainNode:setVisible(true)
        local tag = 100+k
        local parNode = mainNode:getChildByTag(tag)
        if not parNode then 
            local params = {}
            params.parNode = self.m_nodeSmallCrownPar
            params.tblParticles = {"sp_lizi"}
            params.tblPositions = {cc.p(25,25)}
            params.isCreateNewParNode=true
            parNode = createParticles(params)
            parNode:setTag(tag)
            mainNode:addChild(parNode)
        end
    end
    for k=subClassCur+1, subClassMax do 
        local node = self["m_sprPinJie"..k]
        if node then 
            node:setVisible(false)
        end
    end
    self.lastSubClass = subClassCur
    self.subClassMax = subClassMax
    self.bPlay = 0
end

function CrownMainViewEx:onMakeSkill(skillIcon, slot, curLv, maxLv)
    local node = cc.Node:create()
    local iconStr = skillIcon ..".png"
    local itemkuang = CCLoadSprite:call("createSprite", "K_touxiangkuang01.png")
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemkuang, 100, true)
    itemkuang:setPosition(ccp(50, 50))
    node:addChild(itemkuang)
    local itemIcon = CCLoadSprite:call("createSprite", iconStr)
    CCCommonUtilsForLua:call("setSpriteMaxSize", itemIcon, 80, true)
    itemIcon:setPosition(ccp(50, 50))
    node:addChild(itemIcon)

    local node2 = cc.Node:create()
    local lvIcon = CCLoadSprite:call("createSprite", "flag_box.png")
    CCCommonUtilsForLua:call("setSpriteMaxSize", lvIcon, 40, true)
    lvIcon:setPosition(ccp(80, 20))
    node2:addChild(lvIcon)
    maxLv = maxLv or 0
    curLv = curLv or 0
    local lvLabel = cc.Label:createWithSystemFont(curLv.."/"..maxLv, "Helvetica", 16, cc.size(0,0))
    lvLabel:setColor(cc.c3b(255, 255, 255))
    lvLabel:setAnchorPoint(cc.p(0.5, 0.5))
    lvLabel:setPosition(ccp(80, 20))
    node2:addChild(lvLabel)

    node:setContentSize(cc.size(100,100))
    if tonumber(self.crownManager.crown_list[self.m_idx].skills[slot].unlock_class) > tonumber(self.crownManager.crown_list[self.m_idx].class) then
        CCCommonUtilsForLua:call("setSpriteGray", itemIcon, true)
    end
    return node, node2
end

function CrownMainViewEx:removeWaitInterface()
    if self.waitInterface then
        self.waitInterface:call("remove")
        self.waitInterface = nil
    end
end

function CrownMainViewEx:onEnter()
    self:setTouchEnabled(true)
    self.bPlay = 0
    local function callback1()
        if self.bPlay == 0 then
            self.bPlay = 1
        end 
        self:updateView() 
    end
    local function callback2() self:removeWaitInterface() end
    local function callback3() self:onShowParticle2() end
    local function callback4() self:onShowParticle3() end
    local function callback5() self:updateView() end
    local handler1 = self:registerHandler(callback1)
    local handler2 = self:registerHandler(callback2)
    local handler3 = self:registerHandler(callback3)
    local handler4 = self:registerHandler(callback4)
    local handler5 = self:registerHandler(callback5)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "crown.resp")
    CCSafeNotificationCenter:registerScriptObserver(self, handler2, "crown.remove")
    CCSafeNotificationCenter:registerScriptObserver(self, handler3, "crown.advance.success")
    CCSafeNotificationCenter:registerScriptObserver(self, handler4, "crown.advance.fail")
    CCSafeNotificationCenter:registerScriptObserver(self, handler5, "crown.active")
    registerScriptObserver(self, self.delayUpdateView, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.updateRedPoint, MSG_TOOL_CHANGE)
    registerScriptObserver(self, self.onShowDetailByIndex, "MSG_CrownNew2showCrownDetailByIndex") 
    registerScriptObserver(self, self.onUpdateCrown, self.crownManager.msg_unlockCrownCommand) 
    self:setTitleName(getLang("5600002"))
end

function CrownMainViewEx:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "crown.resp")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "crown.remove")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "crown.advance.success")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "crown.advance.fail")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "crown.active")
    unregisterScriptObserver(self, MSG_TOOL_CHANGE)
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, "MSG_CrownNew2showCrownDetailByIndex")
    unregisterScriptObserver(self, self.crownManager.msg_unlockCrownCommand)
    self:setTouchEnabled(false)
    self.crownManager.tblUpNodes = nil
end

function CrownMainViewEx:onUpdateCrown(idx)
    self.m_idx = tonumber(idx or self.m_idx)
    self.crownManager.tblUpNodes = nil
    self.ignoreSubClass = true
    self.isAutoDelayUpdateView = false
    self:updateView(self.m_idx)
    self:updateSkillRedPoint()
end

function CrownMainViewEx:onShowDetailByIndex(dict)
    if dict then 
        local data = dictToLuaTable(dict)
        if data.crownIndex then 
            self:onUpdateCrown(data.crownIndex)
        end
    end
end

function CrownMainViewEx:onTouchBegan(x, y)
    return true
end

function CrownMainViewEx:onTouchEnded(x, y)
end

function CrownMainViewEx:onClickUpBtn()
    if self.toolEnough==false then
        self:onMoreButtonClick()
        return
    else
        if self.bPlay ~= 0 then
            dump("self.bPlay+++0")
            return
        end
        self.m_upBtn:setEnabled(false)
        self:onShowParticle4()
        self.m_parNode3:removeAllChildren()
        self.waitInterface = GameController:call("showWaitInterface1", self.m_upBtn)
        local tinfo = ToolController:call("getToolInfoForLua", tonumber(self.m_good_itemId))
        if tinfo then
            local count = tinfo:call("getCNT")
            if count >= self.m_good_need then
                tinfo:call("setCNT", count-self.m_good_need)
            end
        end
        local upper_limit = self.crownManager.getCrownUpperLimitByClassAndId(self.crownManager.crown_list[self.m_idx].class, self.crownManager.crown_list[self.m_idx].crownId)
        if tostring(self.crownManager.crown_list[self.m_idx].lv) == upper_limit then --进阶锻造
            self.currentUpType = UpType.jinjie
            self.crownManager.advance(self.crownManager.crown_list[self.m_idx].crownId)
            --标记今天已经进阶过
            require("game.tipsEvent.TipsEventManager"):signHaveDoneToday("TipsEvent_Crown_Advance")
        else
            self.currentUpType = UpType.shengji
            self.crownManager.upgrade(self.crownManager.crown_list[self.m_idx].crownId)
            self:onShowParticle1()
        end
    end
end

function CrownMainViewEx:onLeftBtnClick(  )
    self.crownManager.tblUpNodes = nil
    self.ignoreSubClass = true
    self.isAutoDelayUpdateView = false
    self.m_idx = self.crownManager.getLeftIdx(self.m_idx)
    self:updateView(self.m_idx)
    self:updateSkillRedPoint()
end

function CrownMainViewEx:onRightBtnClick(  )
    self.crownManager.tblUpNodes = nil
    self.ignoreSubClass = true
    self.isAutoDelayUpdateView = false
    self.m_idx = self.crownManager.getRightIdx(self.m_idx)
    self:updateView(self.m_idx)
    self:updateSkillRedPoint()
end

function CrownMainViewEx:onClickSkill(  )
    local view = Drequire("game.crown.CrownSkillViewEx"):create(1, self.m_idx)
    PopupViewController:addPopupView(view)
end

function CrownMainViewEx:onMoreButtonClick(  )
    local itemId = self.m_good_itemId
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(tostring(itemId))
    PopupViewController:call("addPopupView", view)
end

function CrownMainViewEx:onShowParticle1()
    if true then return end
    self.m_particleNode:removeAllChildren()
    local cnt = #particleTable1
    for i=1,cnt do
        local t = particleTable1[i]
        local particle = ParticleController:call("createParticle", t.name)
        particle:setPosition(t.pos)
        self.m_particleNode:addChild(particle)
    end
    SoundController:call("playEffects", "city_complete")
end

function CrownMainViewEx:onShowParticle2()
    if true then return end
    self.m_particleNode:removeAllChildren()
    local cnt = #particleTable2
    for i=1,cnt do
        local t = particleTable2[i]
        local particle = ParticleController:call("createParticle", t.name)
        particle:setPosition(t.pos)
        self.m_particleNode:addChild(particle)
    end
    local scaleTo1 = cc.ScaleTo:create(0.2, 2)
    local scaleTo2 = cc.ScaleTo:create(0.3, 1)
    local seq = cc.Sequence:create(scaleTo1, scaleTo2)
    self.m_lvproLabel:runAction(seq)
    SoundController:call("playEffects", "city_complete")
end
function CrownMainViewEx:onShowParticle3()
    if true then return end
    self.m_particleNode:removeAllChildren()
    local cnt = #particleTable3
    for i=1,cnt do
        local t = particleTable3[i]
        local particle = ParticleController:call("createParticle", t.name)
        particle:setPosition(t.pos)
        self.m_particleNode:addChild(particle)
    end
    self:onAdvanceFailed()
end

function CrownMainViewEx:onTipsButtonClick( )
    local view = Drequire("game.crown.CrownSkillAttributePopupView"):create(self.m_idx)
    PopupViewController:addPopupView(view)
end

function CrownMainViewEx:onShowParticle4()
    local params = {}
    params.parNode = self.m_iconNodePar
    params.tblParticles = {"sp_Extraction_0","sp_Extraction_1","sp_Extraction_2"}
    createParticles(params)
    if self.lastSubClass == nil then
        self.lastSubClass = 0
    end
    if self:isJinJie() then 
        local nextProIndex = self.lastSubClass+1
        if (self.subClassMax==nil) or nextProIndex > self.subClassMax then 
            return
        end
        local nodeNextPro = self["m_nodeProPinJie"..nextProIndex]
        local aniNode = cc.Node:create()
        self.moveAniNode = aniNode
        self.m_subNode:addChild(aniNode)
        local fromPos = self.m_subNode:convertToNodeSpace(self.m_iconNodePar:convertToWorldSpace(cc.p(0,0)))
        local toPos = self.m_subNode:convertToNodeSpace(nodeNextPro:convertToWorldSpace(cc.p(0,0)))
        local moveto = cc.MoveTo:create(0.3, toPos)
        aniNode:setPosition(fromPos)
        local params = {}
        params.isCreateNewParNode = true
        params.tblParticles = {"sp_expF_1","sp_expF_3"}
        local newParNode = createParticles(params)
        aniNode:addChild(newParNode)
        local action = cc.Sequence:create(moveto, cc.DelayTime:create(0.2), cc.ScaleTo:create(0.3, 0), cc.Hide:create())
        aniNode:runAction(action)
    else
        if self.lastClass == nil or self.classMax == nil then 
            return 
        end
        local nextProIndex = self.lastClass+1
        if nextProIndex > self.classMax then 
            return
        end
        local nodeNextPro = self["m_nodeProShenJi"..nextProIndex]
        local aniNode = cc.Node:create()
        self.moveAniNode = aniNode
        self.m_subNode:addChild(aniNode)
        local fromPos = self.m_subNode:convertToNodeSpace(self.m_iconNodePar:convertToWorldSpace(cc.p(0,0)))
        local toPos = self.m_subNode:convertToNodeSpace(nodeNextPro:convertToWorldSpace(cc.p(0,0)))
        toPos.x = toPos.x - 27
        toPos.y = toPos.y + 10
        local moveto = cc.MoveTo:create(0.3, toPos)
        aniNode:setPosition(fromPos)
        local params = {}
        params.isCreateNewParNode = true
        params.tblParticles = {"sp_expF_1","sp_expF_3"}
        local newParNode = createParticles(params)
        aniNode:addChild(newParNode)
        local action = cc.Sequence:create(moveto, cc.DelayTime:create(0.2), cc.ScaleTo:create(0.3, 0), cc.Hide:create())
        aniNode:runAction(action)
    end
end

function CrownMainViewEx:onShowParticle5()
    self.m_parNode3:removeAllChildren()
    local rect = self.m_upBtn:getContentSize()
    local tmpStart = "ShowFire_"
    local maxP = rect.width/2
    local zero = cc.p(0,0)
    for i = 1, 5, 1 do
        local particle = ParticleController:call("createParticle", tmpStart .. i, zero,maxP)
        particle:setPosVar(cc.p(rect.width/2, 0))
        particle:setPosition(cc.p(0, rect.height/2))
        self.m_parNode3:addChild(particle)
        
        local particle1 = ParticleController:call("createParticle", tmpStart .. i, zero,maxP)
        particle1:setPosVar(cc.p(rect.width/2, 0))
        particle1:setPosition(cc.p(0, -rect.height/2))
        self.m_parNode3:addChild(particle1)
    end
    
    tmpStart = "ShowFireUp_"
    maxP = rect.height/4
    for i = 1, 5, 1 do
        local particle = ParticleController:call("createParticle", tmpStart .. i, zero,maxP)
        particle:setPosVar(cc.p(0, rect.height/2))
        particle:setPosition(cc.p(-rect.width/2, 0))
        self.m_parNode3:addChild(particle)
        
        local particle1 = ParticleController:call("createParticle", tmpStart .. i, zero,maxP)
        particle1:setPosVar(cc.p(0, rect.height/2))
        particle1:setPosition(cc.p(rect.width/2, 0))
        self.m_parNode3:addChild(particle1)
    end
end

function CrownMainViewEx:onAdvanceFailed()
    local scaleTo1 = cc.ScaleTo:create(0.2, 2)
    local scaleTo2 = cc.ScaleTo:create(0.3, 1)
    local seq = cc.Sequence:create(scaleTo1, scaleTo2)
    SoundController:call("playEffects", "city_complete")
end

function CrownMainViewEx:onTipBtnClick()
    local params = {}
    params.title = ""
    params.info = getLang("5600242")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

return CrownMainViewEx
