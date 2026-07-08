local CrownMainViewEx2023 = class("CrownMainViewEx2023", 
    function (  )
        return PopupBaseView:call("create")
    end
)

gtblStandardClr = {
    gray1=cc.c3b(222, 222, 222),
    gray2=cc.c3b(147, 147, 147),
    yellow1=cc.c3b(236, 220, 170)
}

local UpType = {
    unknow = -1,
    shengji = 0,
    jinjie = 1
}

function CrownMainViewEx2023:create(idx, dominionIndex)
    local ret = CrownMainViewEx2023.new()
    if ret:initView(idx, dominionIndex) == false then
      return nil
    end
    return ret
end

function CrownMainViewEx2023:initView(idx, dominionIndex)
    Dprint("CrownMainViewEx2023:initView+++:", idx, dominionIndex)
    -- if (self:init(true, 0) == false) then
    --     return false
    -- end
    if not self:init() then
        return false
    end
    self.m_idx = idx
    self.dominionIndex = dominionIndex
    self.canClickUp = true
    self.proShenJiIdleAnis = {}
    self.crownProShenJiActiveAnis = {} 
    self.m_showPowerAni = false

    self:setHDPanelFlag(true)
    self.crownManager = require("game.crown.CrownManager")
    self.crownManager.tblUpNodes = nil
    CCLoadSprite:call("doResourceByCommonIndex", 105, true)
    CCLoadSprite:call("doResourceByCommonIndex", 209, true)
    
    local proxy = cc.CCBProxy:create()
    local ccbiUrl = "CrownMainViewEx2023.ccbi"
    local tmpCCB = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(tmpCCB)
    self:setContentSize(tmpCCB:getContentSize())
    self:call("setModelLayerOpacity",100)

    self:changeBGHeight(self.m_buildBG)
    local extH = self:getExtendHeight()
    self.m_buildBG:setPositionY(self.m_buildBG:getPositionY()-extH*0.5)
    self.m_zsDoor:setPositionY(self.m_zsDoor:getPositionY()-extH)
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

    self:updateView(self.m_idx)
    self.m_equipLabel:setString(getLang("5600024"))
    CCCommonUtilsForLua:setButtonTitle(self.m_btnActive, getLang("5600167"))
    CCCommonUtilsForLua:setButtonTitle(self.m_btnUnlock, getLang("5600250"))

    -- local params = {}
    -- params.parNode = self.m_nodeShengJiPar
    -- params.isClearBeforeAdd = true
    -- params.tblParticles = {"sp_shengji"}
    -- params.tblPositions= {cc.p(5,0)}
    -- createParticles(params)
    if CCCommonUtilsForLua:isIosAndroidPad() then 
        self.m_nodeTopTitle:setPositionY(5) 
    end
    if CCCommonUtilsForLua:call("checkBeIphoneX") then
        self.m_nodeBottomNew:setPositionY(self.m_nodeBottomNew:getPositionY() + Cocos_iPhoneXBottomSpace)
    end

    self:initCResponseHandler()
    return true
end

function CrownMainViewEx2023:addPropTitle(propTitle, curY)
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

    local curState = self.curCrownData.state
    if curState == self.crownManager.crownState_notActive then 
        local title4 = cc.Label:createWithSystemFont("("..getLang("52237461")..")", "Helvetica", 18, cc.size(0,0))
        title4:setColor(cc.c3b(147, 147, 147))
        title4:setAnchorPoint(cc.p(0, 0))
        title4:setPosition(ccp(340, curY-25))
        self.m_scrollView:addChild(title4)
    end
end

function CrownMainViewEx2023:addSamllCrown()
    local crownData = self.sourceSmallTbl[self.m_idx]
    -- dump(crownData, " CrownMainViewEx2023 addSamllCrown crownData")
    self.m_nodeSmallCrown:removeAllChildren()
    local node = Drequire("game.crown.CrownSmallCell"):create()
    if crownData and node then 
        node:refreshCell(crownData)
        node:ignoreAnchorPointForPosition(false)
        node:setAnchorPoint(0.5,0.5)
        self.m_nodeSmallCrown:addChild(node)
    end
end

function CrownMainViewEx2023:isJinJie()
    if self:isMaxMax() then 
        Dprint('ismaxmax %%%%%%%**&&&&&&&&')
        return false
    end
    local curCrown = self.curCrownData 
    local bJinJie = false
    local upper_limit = self.crownManager.getCrownUpperLimitByClassAndId(curCrown.class, curCrown.crownId)
    if tostring(curCrown.lv) == upper_limit then --class is full
        local nextClassStr = self.crownManager.getCrownDesc(curCrown.class, curCrown.subClass+1, curCrown.crownId)
        if nextClassStr == "" then 
            nextClassStr = self.crownManager.getCrownDesc(curCrown.class+1, 1, curCrown.crownId)
        end
        if string.isNilOrEmpty(nextClassStr) == false then 
            bJinJie = true
        end
    end
    Dprint(bJinJie,"isJinJie+++")
    return bJinJie
end

function CrownMainViewEx2023:onClickActive()
    local params = {}
    params.crownId = self.curCrownData.crownId
    params.dominionIndex = self.dominionIndex
    local view = Drequire("game.crown.CrownActiveAckView"):create(params)
    if view then
        PopupViewController:addPopupView(view)
    end
end

function CrownMainViewEx2023:onClickUnlock()
    local crownData = self.sourceSmallTbl[self.m_idx]
    if not crownData then
        return 
    end
    -- dump(crownData, " CrownMainViewEx2023 onClickUnlock crownData")
    local view = Drequire("game.crown.CrownUnlockView"):create(crownData)
    self.crownManager.unlockFrom = 2
    PopupViewController:addPopupView(view)
end

function CrownMainViewEx2023:updateView(idx)
    if idx == nil then 
        idx = self.m_idx
    end
    self.m_idx = idx
	self.prePageIdx = self.m_idx
    Dprint('self.m_idx :', self.m_idx , "self.prePageIdx :", self.prePageIdx )
    self.sourceData = self.crownManager.getCrownListByDominionIdx(self.dominionIndex)
    self.sourceSmallTbl = self.crownManager.getCrownSamllCellData2023(self.crownManager.usedForType_Detail, self.dominionIndex)
    local crownData = self.sourceData[self.m_idx]
    self.curCrownData = crownData
    self.maxIndex = #self.sourceData
    
    self:updateTopCrownInfo(crownData)
    self:updateCenterBottom()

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

    local power = self:getSingleImperialCrownPower(self.curCrownData.crown_id, self.curCrownData.level, self.curCrownData.class, self.curCrownData.subClass)
    self.m_lblPower:setString(CC_CMDITOA(power))
    self.m_nodePower:setVisible(power > 0)
    self.m_nodePower:setPositionX(0 - (40+self.m_lblPower:getContentSize().width)/2)

    if PowerCtrl:isOpenUpgradeFlyPower() then
        if self.m_showPowerAni == true then
            local subPower = power - self.curPower
            local extH = self:getExtendHeight()
            PowerCtrl:getInstance():showPowerAni(self, subPower, ccp(self:getContentSize().width/2, self:getContentSize().height/2 - extH*0.5))
        end
	end
    self.curPower = power
    self.m_showPowerAni = false
end

-- 更新神器技能
function CrownMainViewEx2023:updateSkill(crownData, idx)
    local skillData = crownData.skills
    self.m_equipNode:setVisible(skillData and #skillData > 0)
    self.m_sprRedPtSkill:setVisible(self.crownManager.chkAllCanUpSkill(idx))
end

function CrownMainViewEx2023:updateRedPoint( )
    local crownId = self.curCrownData.crownId
    self.m_sprRedPoint:setVisible(self.crownManager.hasRedPoint(crownId))
end

function CrownMainViewEx2023:showMaxInfo( )
    self.m_maxMsgLabel:setString(getLang("5600236"))
    self.m_upBtn:setEnabled(false)
    self.m_nodeProPingJie:setVisible(false)
    self.m_nodeProDengJi:setVisible(true)
    -- self.m_nodeShengJiPar:setVisible(false)
    -- self.m_parNode3:setVisible(false)
    self.m_nodeConsume:setVisible(false)
    local curCrown = self.curCrownData
    self.m_labelProName:setString(getLang("5600259")..":")
    local lower_limit = self.crownManager.getCrownLowerLimitByClassAndId(curCrown.class, curCrown.crownId)
    local curLv = curCrown.lv-tonumber(lower_limit)
    self.m_labelCurPro:setString(getLang("5600263", tostring(curLv), tostring(curCrown.class)))
    self.m_levelBar:setScaleX(1)
    self.m_nodeProLight:setVisible(false)
    self.m_freeMsgLabel:setVisible(false)
    self.m_tipBtn:setVisible(false)
end 

function CrownMainViewEx2023:updateTopCrownInfo(crownData)
    -- self:addRotAni()--delmark 原有环底圆转ani
    self:addSamllCrown()
    self:updateSkill(crownData, self.m_idx)
    local nameDialog = self.crownManager.getCrownNameByClassAndId(crownData.class, crownData.crownId)
    local nameStr = getLang(nameDialog)
    self.m_nameLabel:setString(nameStr)

    local baseData = CCCommonUtilsForLua:getPropDictByIdGroup("imperial_crown_base", crownData.crownId)
    self.m_effectLabel:setString(getLang(baseData.effect_dialog))
    if baseData.effect_pic and baseData.effect_pic ~= "" then
        self.m_effectSprite:setSpriteFrame(CCLoadSprite:call("loadResource", baseData.effect_pic))
    end

    local curState = self.curCrownData.state
    self.m_btnActive:setVisible(curState == self.crownManager.crownState_notActive)
    self.m_btnUnlock:setVisible(false)

    local labelClr = gtblStandardClr.gray2
    local curState = self.curCrownData.state
    if curState == self.crownManager.crownState_active then 
        labelClr = gtblStandardClr.yellow1
        self.m_activateLabel:setString(getLang("5600221"))
    elseif curState == self.crownManager.crownState_notActive then
        self.m_activateLabel:setString(getLang("5600222"))
    else
        self.m_activateLabel:setString(getLang("5600250"))
    end
    self.m_activateLabel:setColor(labelClr)
    self.m_actBgLight:setVisible(curState == self.crownManager.crownState_active)
    self.m_actBgGray:setVisible(curState ~= self.crownManager.crownState_active)
end

function CrownMainViewEx2023:updateCenterBottom()
    Dprint("CrownMainViewEx2023:updateCenterBottom+++")
    -- 进度
    self:updateProgress()
    -- 属性
    local curCrown = self.curCrownData
    local bJinJie = self:isJinJie()
    self:updateAttrs(bJinJie)
    self:playAttrUpEfc()--属性up闪光

    -- 品阶/等阶 进度描述和标题 up按钮名
    if bJinJie then 
        self.m_labelProName:setString(getLang("5600259")..":")
        self.m_labelCurPro:setString(getLang("5600262", tostring(curCrown.subClass)))
        self.m_labelProperty:setString(getLang("5600247"))
        self.m_propLabel:setString(getLang("5600261"))
        CCCommonUtilsForLua:setButtonTitle(self.m_upBtn, getLang("5600013"))--提升品阶
    else
        local lower_limit = self.crownManager.getCrownLowerLimitByClassAndId(curCrown.class, curCrown.crownId)
        local curLv = curCrown.lv-tonumber(lower_limit) 
        self.m_labelProName:setString(getLang("5600258")..":")
        self.m_labelCurPro:setString(getLang("5600263", tostring(curLv), tostring(curCrown.class)))
        self.m_labelProperty:setString(getLang("5600246"))
        self.m_propLabel:setString(getLang("5600260"))
        CCCommonUtilsForLua:setButtonTitle(self.m_upBtn, getLang("5600004"))--强化
    end

    self:updateBottomInfo(bJinJie)
    -- end

    if self.m_cresponseNode then
        self.m_cresponseNode:onResponse({
            self.m_labelCurPro
        }, true)
    end
end

function CrownMainViewEx2023:updateBottomInfo(bJinJie)
    local curCrown = self.curCrownData
    local goods = ""
    if bJinJie then
        goods = curCrown.goodsJinJie
    else
        if curCrown.nextLvDesc then 
            goods = curCrown.goods
        end
    end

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
    self.m_priceLabel:setString(tostring(itemNum))

    local freeMsgStr = ""
    if not bJinJie then
        local reduce_item_pre = curCrown.reduce_item_pre
        local reduceItemCount = curCrown.reduceItemCount
        local lastNum = math.floor(itemNum*(1-reduce_item_pre/100))
        if tonumber(reduceItemCount) <= 0 then
        else
            freeMsgStr = getLang("5600241", tostring(reduceItemCount))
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
    self.m_freeMsgLabel:setString(freeMsgStr)
    
    Dprint("self.m_good_itemId+++" , self.m_good_itemId )
    local tinfo = ToolController:call("getToolInfoForLua", tonumber(self.m_good_itemId))
    if tinfo then
        local count = tinfo:call("getCNT")
        self.m_iconNumLabel:setString(tostring(count).."/")
        if count < tonumber(self.m_good_need) then
            self.toolEnough = false
        end
        local lbColor = self.toolEnough and cc.c3b(236, 220, 170) or cc.c3b(255, 0, 0)
        self.m_iconNumLabel:setColor(lbColor)
    end

    self.m_upBtn:setEnabled(self.curCrownData.state ~= self.crownManager.crownState_notHave)
    self.m_nodeConsume:setVisible(true)
    self.m_maxMsgLabel:setString("")
    self:updateRedPoint()

    if self:isMaxMax() then 
        self:showMaxInfo()
    end
end

function CrownMainViewEx2023:isMaxMax()
    return  self.curCrownData.isMax == "1"
end

function CrownMainViewEx2023:updateAttrs(bJinJie)
    self.m_scrollView:getContainer():removeAllChildren()
    local curCrown = self.curCrownData
    local propTitle = "5600225"

    local curY = 0
    local tblNextLvParams = {}
    local classDesc = self.crownManager.getCrownDesc(curCrown.class, curCrown.subClass, curCrown.crownId)
    local classValues = self.crownManager.getCrownValue(curCrown.class, curCrown.subClass, curCrown.crownId)
    local desc = curCrown.desc
    local values = curCrown.value
    -- 下一级
    local nClassDesc = "" 
    local nClassValues = ""
    if bJinJie then
        nClassDesc = self.crownManager.getCrownDesc(curCrown.class, curCrown.subClass+1, curCrown.crownId)
        nClassValues = self.crownManager.getCrownValue(curCrown.class, curCrown.subClass+1, curCrown.crownId)
        if nClassDesc == "" then 
            nClassDesc = self.crownManager.getCrownDesc(curCrown.class+1, 1, curCrown.crownId)
        end
        if nClassValues == "" then 
            nClassValues = self.crownManager.getCrownValue(curCrown.class+1, 1, curCrown.crownId)
        end
    else
        nClassDesc = curCrown.nextLvDesc 
        nClassValues = curCrown.nextLvValue
    end
    
    if nClassDesc and nClassDesc ~= "" then
        local changeDesc = nClassDesc
        local changeValues = nClassValues
        local curDesc = bJinJie and classDesc or desc
        local curValues = bJinJie and classValues or values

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
                    if bJinJie then
                        endMsgValue = endMsgValue.."|0%"
                    end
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
                    endVal = endVal.."|0%"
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

    local effectDesc,effectValues =  self.crownManager.delSameBufDesc(desc,values, classDesc, classValues)
    if effectDesc ~= "" then --当前属性
        local propNode1 = self.crownManager.makeEffectMsgNodeEx(effectDesc, effectValues, self.m_idx, tblNextLvParams, self.dominionIndex)
        propNode1:setPosition(ccp(0,curY))
        self.m_scrollView:addChild(propNode1)
        
        curY = curY + propNode1:getContentSize().height
        self:addPropTitle(propTitle, curY)
        curY = curY + 30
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
end

function CrownMainViewEx2023:updateProgress()
    local bJinJie = self:isJinJie()
    Dprint("CrownMainViewEx2023:updateProgress+bJinJie:++", bJinJie)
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


    -- dump(self.crownManager.tblUpNodes, "self.crownManager.tblUpNodes")
    -- self.ignoreSubClass = false
    self.currentUpType = UpType.unknow
end

function CrownMainViewEx2023:playAttrUpEfc()
    if table.isNilOrEmpty(self.crownManager.tblUpNodes) or not self.playAttrUp then
        return
    end
    self.playAttrUp = false

    for k,node in pairs(self.crownManager.tblUpNodes) do 
        local animationObj = self.crownManager.addCrownEff("wenzishanshuo",node)
        if animationObj then
            animationObj:setAnimation(0, "animation", false)
        end
    end
end

-- 等级提升
function CrownMainViewEx2023:updateProShenJi()
    local curCrown = self.curCrownData
    local lower_limit = self.crownManager.getCrownLowerLimitByClassAndId(curCrown.class, curCrown.crownId)
    local upper_limit = self.crownManager.getCrownUpperLimitByClassAndId(curCrown.class, curCrown.crownId)
    local lastLv = tonumber(upper_limit) - curCrown.lv
    local proValue = 1 - lastLv/(tonumber(upper_limit)-tonumber(lower_limit))
    local curClass = curCrown.lv-tonumber(lower_limit)
    local barValue = proValue == 1 and 1 or (proValue + 0.03)
   
    self.lastClass = curCrown.lv-tonumber(lower_limit)
    self.classMax = (tonumber(upper_limit)-tonumber(lower_limit))
    -- 
    Dprint("lastLv:", lastLv, 'proValue:', proValue, "curClass:", curClass, "barValue:", barValue)
    local function getCurClassPosX(classIndex) 
        local posx = 0
        local node = self["m_nodeProShenJi"..classIndex]
        if node then 
            posx = node:getPositionX()
        end
        return posx
    end

    Dprint("barValue:", barValue, curClass, "classPosIdx:", classPosIdx)
    local classPosIdx = curClass < self.classMax and curClass+1 or self.classMax
    if self.playFaqiuActiveType == 2 then
        self.playFaqiuActiveType = -1
        self.m_levelBar:stopAllActions()
        self.m_nodeProLight:stopAllActions()
        if self.preBarValue then
            self.m_levelBar:setScaleX(self.preBarValue)
        end
        if self.preClassPosIdx then
            local posx = getCurClassPosX(self.preClassPosIdx)
            self.m_nodeProLight:setPositionX(posx-11)
        end

        local fqActiveSpNode = self["m_nodeProShenJiAni"..curClass]
        if not self.crownProShenJiActiveAnis[curClass] then
            local animationObj = self.crownManager.addCrownEff("faqiu_activate",fqActiveSpNode)
            self.crownProShenJiActiveAnis[curClass] = animationObj
        end
        if self.crownProShenJiActiveAnis[curClass] then
            fqActiveSpNode:setVisible(true)
            self.crownProShenJiActiveAnis[curClass]:setScale(0.5)
            self.crownProShenJiActiveAnis[curClass]:setAnimation(0, "animation", false)
            Dprint('play faqiu_active.dengji..&&&&&&')
        end

        local scaleTo1 = cc.ScaleTo:create(0.5, barValue, 1)
        local posxTo = getCurClassPosX(classPosIdx)-11
        if curClass == self.classMax then
            posxTo = self.m_levelBar:getContentSize().width
        end
        local moveto = cc.MoveTo:create(0.5, ccp(posxTo,self.m_nodeProLight:getPositionY()))
        local function callback1()
            self.bPlay = 0
            self.m_nodeProLight:setVisible(curClass < self.classMax)
            Dprint('endnndnd....')
        end 
        local fun1 = cc.CallFunc:create(callback1)
        local seq = cc.Sequence:create(cc.DelayTime:create(0.2), scaleTo1, fun1)
        self.m_levelBar:runAction(seq)
        self.m_nodeProLight:runAction(cc.Sequence:create(cc.DelayTime:create(0.2), moveto))
        self.m_nodeProLight:setVisible(true)
    else
        self.m_levelBar:setScaleX(barValue)--proValue
        local posx = getCurClassPosX(classPosIdx)
        self.m_nodeProLight:setPositionX(posx-11)
        self.m_nodeProLight:setVisible(curClass < self.classMax)
    end 

    local function playFaqiuIdle() 
        for index = 1, self.classMax do
            local node = self["m_nodeProShenJi"..index]
            node:setVisible(index <= curClass)
            if index > curClass then 
                -- node:removeAllChildren()
            else
                if not self.proShenJiIdleAnis[index] then
                    local animationObj = self.crownManager.addCrownEff("faqiu_idle",node)
                    self.proShenJiIdleAnis[index] = animationObj
                end
                if self.proShenJiIdleAnis[index] then
                    self.proShenJiIdleAnis[index]:setScale(0.5)
                    -- local a = math.random(0, 20) -- Dprint('a:', a)
                    self.proShenJiIdleAnis[index]:setAnimation(60, "animation", true)
                    self.proShenJiIdleAnis[index]:setTimeScale(0.75)
                end
            end
        end  
    end
    self.preClassPosIdx = classPosIdx
    self.preBarValue = barValue
    -- runTimeDelayFunc(self, playFaqiuIdle, 0)
    playFaqiuIdle()
   
    Dprint('self.lastClas:', self.lastClass, "self.classMax:", self.classMax)
end

-- 品阶
function CrownMainViewEx2023:updateProJinJie()
    local subClassCur = tonumber(self.curCrownData.subClass)
    local subClassMax = tonumber(self.curCrownData.totalSubClass)
    Dprint("subClassCur:", subClassCur, "subClassMax:", subClassMax)

    for k=1, 10 do 
        local node = self["m_nodeProPinJie"..k]
        if node then 
            node:removeAllChildren()
        end
    end
    for k=1, subClassMax do 
        local node = self["m_nodeProPinJie"..k]
        if node and k <= subClassCur then 
            local animationObj = self.crownManager.addCrownEff("faqiu_idle",node)
            if animationObj then
                animationObj:setAnimation(0, "animation", false)
                animationObj:setTimeScale(0.75)
            end

            if subClassCur == k and self.playFaqiuActiveType == 1 then
                self.playFaqiuActiveType = -1
                local fqActiveSpNode = cc.Node:create()
                node:addChild(fqActiveSpNode)
                local animationObj = self.crownManager.addCrownEff("faqiu_activate",fqActiveSpNode)
                if animationObj then
                    animationObj:setAnimation(0, "animation", false)
                    Dprint('play faqiu_active...&&&&&&')
                end
            end
        end
    end
    
    self.lastSubClass = subClassCur
    self.subClassMax = subClassMax
    self.bPlay = 0
end

function CrownMainViewEx2023:onMakeSkill(skillIcon, slot, curLv, maxLv)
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
    if tonumber(self.curCrownData.skills[slot].unlock_class) > tonumber(self.curCrownData.class) then
        CCCommonUtilsForLua:call("setSpriteGray", itemIcon, true)
    end
    return node, node2
end

function CrownMainViewEx2023:removeWaitInterface()
    if self.waitInterface then
        self.waitInterface:call("remove")
        self.waitInterface = nil
    end
end

function CrownMainViewEx2023:onEnter()
    self:setTouchEnabled(true)
    self.bPlay = 0
    local function callback2() self:removeWaitInterface() end
    local function callback5() self:updateView() end
    local handler2 = self:registerHandler(callback2)
    local handler5 = self:registerHandler(callback5)
    
    CCSafeNotificationCenter:registerScriptObserver(self, handler2, "crown.remove")
    CCSafeNotificationCenter:registerScriptObserver(self, handler5, "crown.active")
    registerScriptObserver(self, self.updateView, "crown.resp")
    registerScriptObserver(self, self.advanceSuccess, "crown.advance.success")
    registerScriptObserver(self, self.upgradeSuccess, "crown.upgrade.success")
    registerScriptObserver(self, self.onUpdateCrown, PAYMENT_COMMAND_RETURN)
    registerScriptObserver(self, self.updateRedPoint, MSG_TOOL_CHANGE)
    registerScriptObserver(self, self.onShowDetailByIndex, "MSG_CrownNew2showCrownDetailByIndex") 
    registerScriptObserver(self, self.onUpdateCrown, self.crownManager.msg_unlockCrownCommand) 
    self:setTitleName(getLang("5600002"))
end

function CrownMainViewEx2023:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "crown.remove")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "crown.active")
    unregisterScriptObserver(self, "crown.resp")
    unregisterScriptObserver(self, "crown.advance.success")
    unregisterScriptObserver(self, "crown.upgrade.success")
    unregisterScriptObserver(self, MSG_TOOL_CHANGE)
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    unregisterScriptObserver(self, "MSG_CrownNew2showCrownDetailByIndex")
    unregisterScriptObserver(self, self.crownManager.msg_unlockCrownCommand)
    self:setTouchEnabled(false)
    self.crownManager.tblUpNodes = nil
end

function CrownMainViewEx2023:onUpdateCrown(idx)
    if type(idx) == "number" or  type(idx) == "string" then
        self.m_idx = tonumber(idx)
    end
    self.crownManager.tblUpNodes = nil
    self:updateView(self.m_idx)
end

function CrownMainViewEx2023:onShowDetailByIndex(dict)
    if dict then 
        local data = dictToLuaTable(dict)
        if data.crownIndex then 
            self:onUpdateCrown(data.crownIndex)
        end
    end
end

function CrownMainViewEx2023:onTouchBegan(x, y)
    return true
end

function CrownMainViewEx2023:onTouchEnded(x, y)
end

function CrownMainViewEx2023:onClickUpBtn()
    if not self.m_upBtn:isEnabled() then
        self.m_upBtn:setEnabled(false)
        return
    end
    if self.toolEnough==false then
        self:onMoreButtonClick()
        return false
    end
    
    -- if self.bPlay ~= 0 then
    --     Dprint(self.bPlay, "self.bPlay+++0")
    --     return
    -- end
    -- self.m_upBtn:setEnabled(false)
    if not self.canClickUp then
        return false
    end
    self.canClickUp = false
    self.waitInterface = GameController:call("showWaitInterface1", self.m_upBtn)
    local tinfo = ToolController:call("getToolInfoForLua", tonumber(self.m_good_itemId))
    if tinfo then
        local count = tinfo:call("getCNT")
        if count >= self.m_good_need then
            tinfo:call("setCNT", count-self.m_good_need)
        end
    end
    local curCrown = self.curCrownData
    local upper_limit = self.crownManager.getCrownUpperLimitByClassAndId(curCrown.class, curCrown.crownId)
    if tostring(curCrown.lv) == upper_limit then --进阶锻造
        self.currentUpType = UpType.jinjie
        self.crownManager.advance(curCrown.crownId)
        --标记今天已经进阶过
        require("game.tipsEvent.TipsEventManager"):signHaveDoneToday("TipsEvent_Crown_Advance")
    else
        self.currentUpType = UpType.shengji
        self.crownManager.upgrade(curCrown.crownId)
        -- self:onShowParticle1()
    end
    return true
end

function CrownMainViewEx2023:onLeftBtnClick()
    self.crownManager.tblUpNodes = nil

    self.prePageIdx = self.m_idx
    self.m_idx = self.m_idx - 1
    if self.m_idx == 0 then
        self.m_idx = self.maxIndex
    end
    self:updateView(self.m_idx)
end

function CrownMainViewEx2023:onRightBtnClick()
    self.crownManager.tblUpNodes = nil

    self.prePageIdx = self.m_idx
    self.m_idx = self.m_idx + 1
    if self.m_idx > self.maxIndex then
        self.m_idx = 1
    end
    self:updateView(self.m_idx)
end

-- 神器技能
function CrownMainViewEx2023:onClickSkill(  )
    local view = Drequire("game.crown.CrownSkillViewEx"):create(1, self.m_idx)
    PopupViewController:addPopupView(view)
end

function CrownMainViewEx2023:onMoreButtonClick(  )
    local itemId = self.m_good_itemId
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(tostring(itemId))
    PopupViewController:call("addPopupView", view)
end
 
function CrownMainViewEx2023:onTipsButtonClick( )
    local view = Drequire("game.crown.CrownSkillAttributePopupView"):create(self.m_idx, self.dominionIndex)
    PopupViewController:addPopupView(view)
end

function CrownMainViewEx2023:onTipBtnClick()
    local params = {}
    params.title = ""
    params.info = getLang("5600242")
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

function CrownMainViewEx2023:advanceSuccess()
    self.canClickUp = true
    self.playFaqiuActiveType = 1 -- 品阶提升
    self.playAttrUp = true
    self.m_showPowerAni = true
    self:updateView() 
end

function CrownMainViewEx2023:upgradeSuccess()
    self.canClickUp = true
    self.playFaqiuActiveType = 2 -- 等级提升
    self.playAttrUp = true
    if self.bPlay == 0 then
        self.bPlay = 1
    end 
    self.m_showPowerAni = true
    self:updateView() 
end

-- 单个神器战力
function CrownMainViewEx2023:getSingleImperialCrownPower(crown_id, level, class, subClass)
	local summary = PowerCtrl:getInstance():getSummary("Single_ImperialCrown")
	local power = summary:summaryPower(crown_id, level, class, subClass)
	return power
end

function CrownMainViewEx2023:initCResponseHandler()
    local params = {}
    params.moduleType = 2
    params.clickBtn = self.m_upBtn
    params.moduleType = 9
    params.requestFun = function()
        return self:onClickUpBtn()
    end
    params.canRequest = function()
        return self.m_upBtn:isEnabled()
    end
    self.m_cresponseNode = Drequire("game.activity.ContinuousResponse.CResponseNode"):create(self, params)
    self.m_nodeCresponseParent:addChild(self.m_cresponseNode)
end

return CrownMainViewEx2023