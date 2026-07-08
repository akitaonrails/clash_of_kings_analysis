local CrownMainView = class("CrownMainView", 
    function (  )
        return PopupBaseView:call("create")
    end
)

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

function CrownMainView:create(idx)
    local ret = CrownMainView.new()
    if ret:initView(idx) == false then
      return nil
    end
    return ret
end

function CrownMainView:initView(idx)
    if (self:init(true, 0) == false) then
        return false
    end
    
    self:setHDPanelFlag(true)
    self.crownManager = require("game.crown.CrownManager")
    CCLoadSprite:call("doResourceByCommonIndex", 105, true)

    CCLoadSprite:call("doResourceByCommonIndex", 209, true)
    -- local crownAd = CCLoadSprite:call("createSprite", "crown_ad_bg.png")
    -- crownAd:setAnchorPoint(ccp(0.5,0))
    -- if crownAd:getContentSize().width > 320 then
    -- else
    --     CCLoadSprite:call("doResourceByCommonIndex", 8, true)
    -- end
    
    
    
    local proxy = cc.CCBProxy:create()
    local ccbiUrl = "CrownMainView.ccbi"
    local tmpCCB = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(tmpCCB)
    -- self:setContentSize(CCDirector:sharedDirector():getIFWinSize())
    self:setContentSize(tmpCCB:getContentSize())
    self:call("setModelLayerOpacity",100)
    self.sel = 1
    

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

    local scrollSkillView = cc.ScrollView:create()
    scrollSkillView:setViewSize(self.m_skillListNode:getContentSize())
    scrollSkillView:ignoreAnchorPointForPosition(true)
    scrollSkillView:setDirection(0)
    scrollSkillView:setClippingToBounds(true)
    scrollSkillView:setBounceable(true)
    self.m_skillListNode:addChild(scrollSkillView)
    self.m_scrollSkillView = scrollSkillView

    local descNode = CommonItemDescNode:call("create", "", "", false)
    self.m_descNode:addChild(descNode)
    descNode:setVisible(false)
    self.descNode = descNode

    self.m_sel1Btn:setVisible(false)
    self.m_sel1Btn:setTouchEnabled(false)
    self.m_sel2Btn:setVisible(false)
    self.m_sel2Btn:setTouchEnabled(false)

    if  not CCCommonUtilsForLua:isFunOpenByKey("imperial_crown_polish_on")  then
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
    
    if not self.crownManager.isNewCrown()  then
        for i=1, #self.crownManager.crown_list do
            if 1 == tonumber(self.crownManager.crown_list[i].state) then 
                idx = i
                break
            end
        end
    end

    self:updateView(idx)
    self.m_skillLabel:setString(getLang("5600024"))  
    self.m_pLabel1:setString(getLang("5600171"))  
    self.m_equipLabel:setString(getLang("5600167"))
    return true
end

function CrownMainView:addPropTitle(propTitle, curY)
    local title1 = cc.Label:createWithSystemFont(getLang(propTitle), "Helvetica", 20, cc.size(0,0))
    title1:setColor(cc.c3b(236, 220, 170))
    title1:setAnchorPoint(cc.p(20, 0))
    title1:setPosition(ccp(0, curY))
    local title2 = cc.Label:createWithSystemFont(getLang("5600168"), "Helvetica", 20, cc.size(0,0))
    title2:setColor(cc.c3b(236, 220, 170))
    title2:setAnchorPoint(cc.p(20, 0))
    title2:setPosition(ccp(460, curY))
    self.m_scrollView:addChild(title1)
    self.m_scrollView:addChild(title2)
end

function CrownMainView:updateView(idx)
    MyPrint("CrownMainView:updateView", idx)
    if idx == nil then 
        idx = self.m_idx
    end
    self.m_idx = idx
    local nameDialog = self.crownManager.getCrownNameByClassAndId(self.crownManager.crown_list[self.m_idx].class, self.crownManager.crown_list[self.m_idx].crownId)
    local nameStr = getLang(nameDialog)

    self.m_nameLabel:setString(nameStr)
    self.m_propLabel:setString(getLang("5600003", nameStr))
    local pic = CCCommonUtilsForLua:getPropById(self.crownManager.crown_list[self.m_idx].crownId, "pic")
    local picSF = CCLoadSprite:call("getSF", pic..".png")
    if not picSF then 
        pic = "PG_upPic"
    end
    local crownAd = CCLoadSprite:call("createSprite",  pic .. ".png")
    MyPrint("pic,nameStr+++,", pic, nameStr) 

    crownAd:setAnchorPoint(ccp(0.5,0))
    if crownAd:getContentSize().width > 320 then
        self.m_adNode:removeAllChildren()
        self.m_adNode:addChild(crownAd)
        if CCCommonUtilsForLua:isIosAndroidPad() then
            crownAd:setPosition(ccp(0,-10))
        end
    else
        CCLoadSprite:call("doResourceByCommonIndex", 8, true)
    end
    
    self.m_upBtn:setEnabled(true)
    local curState = self.crownManager.crown_list[self.m_idx].state
    if curState == self.crownManager.crownState_active then 
        self.m_equipNode:setVisible(false)
        self.m_stateLabel:setString(getLang("5600170"))
        self.m_activateLabel:setString(getLang("5600221"))
        CCCommonUtilsForLua:call("setSpriteGray", self.m_actBg, false)
    elseif curState == self.crownManager.crownState_notActive then
        self.m_equipNode:setVisible(true)
        self.m_stateLabel:setString(getLang("5600169"))
        self.m_activateLabel:setString(getLang("5600222"))
        CCCommonUtilsForLua:call("setSpriteGray", self.m_actBg, true)
    else
        self.m_equipNode:setVisible(false)
        self.m_stateLabel:setString(getLang("5600169"))
        self.m_activateLabel:setString(getLang("5600250"))
        self.m_upBtn:setEnabled(false)
        CCCommonUtilsForLua:call("setSpriteGray", self.m_actBg, true)
    end
    -- dump(self.crownManager.classConfig, "CrownManager.classConfig+++",10)
    -- dump(self.crownManager.crown_list[self.m_idx], "CrownManager.crown_list+++",10)
    
    local upper_limit = self.crownManager.getCrownUpperLimitByClassAndId(self.crownManager.crown_list[self.m_idx].class, self.crownManager.crown_list[self.m_idx].crownId)
    self.upper_limit = upper_limit
    local lower_limit = self.crownManager.getCrownLowerLimitByClassAndId(self.crownManager.crown_list[self.m_idx].class, self.crownManager.crown_list[self.m_idx].crownId)
    -- self.m_lvproLabel:setString("LV."..tostring(self.crownManager.crown_list[self.m_idx].lv).."/"..upper_limit)
    local crownClass = self.crownManager.crown_list[self.m_idx].class
    self.m_lvproLabel:setString(getLang("5600224",tostring(crownClass)))
    local lastLv = tonumber(upper_limit) - self.crownManager.crown_list[self.m_idx].lv
    -- MyPrint("upper_limit, lower_limit, lv, lastLv+++", upper_limit, lower_limit, self.crownManager.crown_list[self.m_idx].lv, lastLv)

    local proValue = 1 - lastLv/(tonumber(upper_limit)-tonumber(lower_limit))
    self.m_levelBar0:setScaleX(proValue)
    self.m_proNumLabel:setString(tostring(proValue*100).."%")
    if self.bPlay == 1 then
        if math.abs(proValue - self.m_levelBar:getScaleX()) < 0.001 then 
            self.m_levelBar:setScaleX(proValue)
            self.bPlay = 0
        else
            self.bPlay = 2
            local scaleTo1 = cc.ScaleTo:create(0.5, proValue, 1)
            local function callback1()
                self.bPlay = 0
                self.m_levelBar:setScaleX(self.m_levelBar0:getScaleX())
            end 
            local fun1 = cc.CallFunc:create(callback1)

            local seq = cc.Sequence:create(scaleTo1, fun1)
            self.m_levelBar:runAction(seq)
            self:onShowParticle4()
        end 
        
    else
        self.m_levelBar:setScaleX(proValue)
    end 
    -- self.m_levelBar:setScaleX(self.crownManager.crown_list[self.m_idx].lv/tonumber(upper_limit))

    self.m_scrollView:getContainer():removeAllChildren()

    CCCommonUtilsForLua:setButtonTitle(self.m_upBtn, getLang("5600004"))
    self.m_funNode:setVisible(true)
    self.m_freeNode:setVisible(false)
    self.m_maxMsgLabel:setString("")

    local curY = 0
    local desc = ""
    local values = ""
    local propTitle = ""
    local goods = ""
    local bJinJie = false
    if tostring(self.crownManager.crown_list[self.m_idx].lv) == upper_limit then --进阶锻造 self.sel == 2
        local nextClassStr = ""
        local curCrown = self.crownManager.crown_list[self.m_idx]
        if self.crownManager.isNewCrown() then 
            nextClassStr = self.crownManager.getCrownDesc(curCrown.class, curCrown.subClass+1, curCrown.crownId)
            if nextClassStr=="" then 
                nextClassStr = self.crownManager.getCrownDesc(curCrown.class+1, 1, curCrown.crownId)
            end
        else
            nextClassStr = self.crownManager.getCrownDescByClassAndId(curCrown.class+1, curCrown.crownId)
        end
        -- MyPrint("nextClassStr+++",nextClassStr)
        -- dump(curCrown, "curCrown+++", 10)
        
        if nextClassStr ~= "" then
            bJinJie = true
            local classDesc = ""--self.crownManager.getCrownDescByClassAndId(self.crownManager.crown_list[self.m_idx].class, self.crownManager.crown_list[self.m_idx].crownId)
            local classValues = ""--self.crownManager.getCrownValueByClassAndId(self.crownManager.crown_list[self.m_idx].class, self.crownManager.crown_list[self.m_idx].crownId)
            desc = self.crownManager.crown_list[self.m_idx].desc
            values = self.crownManager.crown_list[self.m_idx].value

            self.m_propLabel:setString(getLang("5600012", nameStr))
            CCCommonUtilsForLua:setButtonTitle(self.m_upBtn, getLang("5600013"))

            local nClassDesc = ""--self.crownManager.getCrownDescByClassAndId(self.crownManager.crown_list[self.m_idx].class+1, self.crownManager.crown_list[self.m_idx].crownId)
            local nClassValues = ""--self.crownManager.getCrownValueByClassAndId(self.crownManager.crown_list[self.m_idx].class+1, self.crownManager.crown_list[self.m_idx].crownId)
            
            if self.crownManager.isNewCrown() then 
                goods = self.crownManager.getCrownGoods(curCrown.class, curCrown.subClass, curCrown.crownId)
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
            else
                goods = self.crownManager.getCrownGoodsByClassAndId(curCrown.class, curCrown.crownId)
                classDesc = self.crownManager.getCrownDescByClassAndId(curCrown.class, curCrown.crownId)
                classValues = self.crownManager.getCrownValueByClassAndId(curCrown.class, curCrown.crownId)
                nClassDesc = self.crownManager.getCrownDescByClassAndId(curCrown.class+1, curCrown.crownId)
                nClassValues = self.crownManager.getCrownValueByClassAndId(curCrown.class+1, curCrown.crownId)
            end
            -- MyPrint("classDesc,classValues:",classDesc,classValues)
            -- MyPrint("nClassDesc,nClassValues:",nClassDesc,nClassValues)
            -- dump(self.crownManager.crown_list, "self.crownManager.crown_listk+++",10)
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
                        local propNode1 = self.crownManager.makeChangeEffectMsgNode(endDes, endVal, strValue)
                        propNode1:setPosition(ccp(0,curY))
                        self.m_scrollView:addChild(propNode1)
                        curY = curY + propNode1:getContentSize().height
                        self:addPropTitle(propTitle, curY)
                        curY = curY + 30
                    end
                end
            end
            
            if desc ~="" and classDesc ~= "" then
                desc = desc.."|"..classDesc
                values = values.."|"..classValues
            end
            propTitle = "5600225"
            if desc ~= "" then --当前属性
                local propNode1 = self.crownManager.makeEffectMsgNode(desc, values, self.m_idx)
                propNode1:setPosition(ccp(0,curY))
                self.m_scrollView:addChild(propNode1)
                curY = curY + propNode1:getContentSize().height
                self:addPropTitle(propTitle, curY)
                curY = curY + 30
            end
            self:onShowParticle5()
        else
            self.m_funNode:setVisible(false)
            self.m_maxMsgLabel:setString(getLang("5600236"))
        end
    end
    
    if bJinJie==false then
        local curCrown = self.crownManager.crown_list[self.m_idx]
        if self.crownManager.isNewCrown() then 
            desc = self.crownManager.getCrownDesc(curCrown.class, curCrown.subClass, curCrown.crownId)
            values = self.crownManager.getCrownValue(curCrown.class, curCrown.subClass, curCrown.crownId)
        else
            desc = self.crownManager.getCrownDescByClassAndId(curCrown.class, curCrown.crownId)
            values = self.crownManager.getCrownValueByClassAndId(curCrown.class, curCrown.crownId)
        end
       
        local classDesc = desc
        local classValues = values

        changeDesc = ""
        changeValues = ""
        propTitle = ""
        desc = self.crownManager.crown_list[self.m_idx].desc
        values = self.crownManager.crown_list[self.m_idx].value

        if self.crownManager.crown_list[self.m_idx].nextLvDesc then
            changeDesc = self.crownManager.crown_list[self.m_idx].nextLvDesc
            changeValues = self.crownManager.crown_list[self.m_idx].nextLvValue
            local curDesc = desc
            local curValues = values
            propTitle = "5600226"
            if goods == "" then
                goods = self.crownManager.crown_list[self.m_idx].goods
            end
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

                if endMsgValue ~= "" then --显示下一等级属性
                    local propNode1 = self.crownManager.makeChangeEffectMsgNode(endDes, endVal, strValue)
                    propNode1:setPosition(ccp(0,curY))
                    self.m_scrollView:addChild(propNode1)
                    curY = curY + propNode1:getContentSize().height
                    self:addPropTitle(propTitle, curY)
                    curY = curY + 30
                end
            end
            
        else
            self.m_funNode:setVisible(false)
            self.m_maxMsgLabel:setString(getLang("5600236"))
        end

        if desc ~="" and classDesc ~= "" then
            desc = desc.."|"..classDesc
            values = values.."|"..classValues
        end
        propTitle = "5600225"
        if desc ~= "" then --当前等级打磨属性
            local propNode1 = self.crownManager.makeEffectMsgNode(desc, values, self.m_idx)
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
            CCCommonUtilsForLua:call("createGoodsIcon", tonumber(itemId), self.m_iconNode, CCSizeMake(70, 70))
            local nameToolStr = getLang(CCCommonUtilsForLua:call("getPropById", tostring(itemId), "name"))
            self.m_toolLabel:setString(getLang("5600227", nameToolStr, ""))
            self.m_toolmsgLabel:setString(getLang("5600009"))

            self.m_good_itemId = itemId
            self.m_good_need = tonumber(itemNum)
            
        end
        CCCommonUtilsForLua:setButtonTitle(self.m_moreButton, getLang("5600229"))
    end
    self.m_luckyMsgLabel:setString(getLang("5600014", nameStr))

    local luckStr = getLang("5600010")
    if self.crownManager.isNewCrown() then 
        luckStr = getLang("5600245")
    end
    self.m_luckyLabel:setString(luckStr)

    setLabelReduce(self.m_priceLabel, 0)
    if bJinJie then
        
        local luckyBarScale = 0
        local luckyMsg2LabelStr = ""
        if self.crownManager.isNewCrown() then 
            luckyMsg2LabelStr = self.crownManager.crown_list[self.m_idx].subClass.."/"..self.crownManager.crown_list[self.m_idx].totalSubClass
            luckyBarScale = tonumber(self.crownManager.crown_list[self.m_idx].subClass)/tonumber(self.crownManager.crown_list[self.m_idx].totalSubClass)
        else
            local maxLuckyValue = self.crownManager.getCrownLuckyValueByClassAndId(self.crownManager.crown_list[self.m_idx].class, self.crownManager.crown_list[self.m_idx].crownId)
            luckyMsg2LabelStr = tostring(self.crownManager.crown_list[self.m_idx].luckyPoint).."/"..maxLuckyValue
            luckyBarScale = self.crownManager.crown_list[self.m_idx].luckyPoint/tonumber(maxLuckyValue)
        end
        self.m_luckyMsg2Label:setString(luckyMsg2LabelStr)
        self.m_luckyBar:setScaleX(luckyBarScale)
        local success_rate = self.crownManager.getCrownSuccessRateByClassAndId(self.crownManager.crown_list[self.m_idx].class, self.crownManager.crown_list[self.m_idx].crownId)
        self.m_toolmsgLabel:setString( getLang("5600011", tostring(tonumber(success_rate)/100).."%") )
        self.m_luckyNode:setVisible(true)

        self.m_priceLabel:setString(tostring(itemNum))
        local priceLabelX = self.m_toolLabel:getPositionX() + self.m_toolLabel:getContentSize().width
        self.m_priceLabel:setPositionX(priceLabelX)

        local multiple_lucky_pre = self.crownManager.crown_list[self.m_idx].multiple_lucky_pre
        local increaseLuckyCount = self.crownManager.crown_list[self.m_idx].increaseLuckyCount
        self.m_luckyMsg3Label:setString(multiple_lucky_pre.."%")
        if tonumber(increaseLuckyCount)>0 then
            self.m_luckyMsg3Node:setVisible(true)
        else
            self.m_luckyMsg3Node:setVisible(false)
        end
    else
        self.m_luckyNode:setVisible(false)

        self.m_priceLabel:setString(tostring(itemNum))
        local priceLabelX = self.m_toolLabel:getPositionX() + self.m_toolLabel:getContentSize().width
        self.m_priceLabel:setPositionX(priceLabelX)

        local reduce_item_pre = self.crownManager.crown_list[self.m_idx].reduce_item_pre
        local reduceItemCount = self.crownManager.crown_list[self.m_idx].reduceItemCount
        local lastNum = math.floor(itemNum*(1-reduce_item_pre/100))

        if tonumber(reduceItemCount) <= 0 then
            self.m_freeNode:setVisible(false)
        else
            self.m_freeNode:setVisible(true)
            self.m_freePriceLabel:setString((-reduce_item_pre).."%")
            self.m_freeMsgLabel:setString(getLang("5600241", tostring(reduceItemCount)))
            setLabelReduce(self.m_priceLabel, 1, CC_CMDITOA(lastNum), true)
            self.m_good_need = lastNum
        end
        
    end

    local tinfo = ToolController:call("getToolInfoForLua", tonumber(self.m_good_itemId))
    if tinfo then
        local count = tinfo:call("getCNT")
        self.m_iconNumLabel:setString(tostring(count))
        if count < tonumber(self.m_good_need) then
            self.toolEnough = false
        end
    end
    self:onUpdateSkill()

end

function CrownMainView:onUpdateSkill()
    self.cellVec = {}
    local curX = 0
    self.m_scrollSkillView:getContainer():removeAllChildren()
    local node = cc.Node:create()

    for i=1,10 do
        local slot = tostring(i)
        if self.crownManager.crown_list[self.m_idx].skills[i] then
            local skillData = self.crownManager.crown_list[self.m_idx].skills[i]
            local cell, lvCell = self:onMakeSkill(skillData.icon, i, skillData.curLv, skillData.maxLv)
            cell:setPosition(ccp(curX, 0))
            lvCell:setPosition(ccp(curX, 0))
            self.m_scrollSkillView:addChild(cell)
            node:addChild(lvCell)
            self.cellVec[i] = cell
            curX = curX+110
        else
            break
        end
    end
    local selSpr = CCLoadSprite:call("createSprite", "K_touxiangkuang02.png")
    CCCommonUtilsForLua:call("setSpriteMaxSize", selSpr, 100, true)
    selSpr:setAnchorPoint(ccp(0,0))
    selSpr:setPosition(ccp(0, 0))
    self.m_scrollSkillView:addChild(selSpr)
    self.selSpr = selSpr
    self.m_scrollSkillView:setContentSize(cc.size(curX, 110))
    self.m_scrollSkillView:addChild(node)
end

function CrownMainView:onMakeSkill(skillIcon, slot, curLv, maxLv)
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

function CrownMainView:onEnterFrame() --注销掉 不重置了
    -- local now = GlobalData:call("getTimeStamp")
    -- --延迟两秒刷新幸运值倒计时
    -- if (now == atoi(self.crownManager.crown_list[self.m_idx].luckyPointResetTime) + 2) then
    --     self.crownManager.crown_list[self.m_idx].luckyPointResetTime = -1
    --     self.crownManager.crown_list[self.m_idx].updateResetTime(self.crownManager.crown_list[self.m_idx].crownId)
    -- end
end

function CrownMainView:removeWaitInterface()
    if self.waitInterface then
        self.waitInterface:call("remove")
        self.waitInterface = nil
    end
end

function CrownMainView:onEnter()
    self:onEnterFrame()
    self.entry = tonumber(self:getScheduler():scheduleScriptFunc(function (  )
        self:onEnterFrame()
    end, 1.0, false))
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
    local function callback5() 
        local nameDialog = self.crownManager.getCrownNameByClassAndId(self.crownManager.crown_list[self.m_idx].class, self.crownManager.crown_list[self.m_idx].crownId)
        local nameStr = getLang(nameDialog)
        YesNoDialog:show(getLang('5600233', nameStr))
        self:updateView() 
    end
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
    self:setTitleName(getLang("5600002"))
end

function CrownMainView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "crown.resp")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "crown.remove")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "crown.advance.success")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "crown.advance.fail")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "crown.active")
    self:getScheduler():unscheduleScriptEntry(self.entry)
    self:setTouchEnabled(false)
end

function CrownMainView:onTouchBegan(x, y)
    if isTouchInside(self.m_descNode, x, y) then
        self.descNode:setVisible(true)
        self.descNode:call("setItemNameAndContent", getLang("5600015"), getLang("5600016").."\n"..getLang("5600017"))
        local contentSize = self.descNode:getContentSize()
        self.descNode:setPosition(ccp(contentSize.width*0.5, contentSize.height*0.5))
    end
    return true
end

function CrownMainView:onTouchEnded(x, y)
    self.descNode:setVisible(false)
    if (isTouchInside(self.m_skillListNode, x, y)) then
        if isTouchInside(self.m_skillListNode, x, y) then
            for i,v in ipairs(self.cellVec) do
                if isTouchInside(v, x, y) then
                    self.selSpr:setPosition(v:getPosition())
                    local view = Drequire("game.crown.CrownSkillView"):create(i, self.m_idx)
                    PopupViewController:addPopupView(view)
                    break
                end
            end
        end
    else
    end
end

function CrownMainView:onClickUpBtn()
    if self.toolEnough==false then
        -- CCCommonUtilsForLua:call("flyHint", "", "", getLang("102198"))
        self:onMoreButtonClick()
        return
    else
        if self.bPlay ~= 0 then
            return
        end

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
            self.crownManager.advance(self.crownManager.crown_list[self.m_idx].crownId)
            --标记今天已经进阶过
            require("game.tipsEvent.TipsEventManager"):signHaveDoneToday("TipsEvent_Crown_Advance")
        else
            self.crownManager.upgrade(self.crownManager.crown_list[self.m_idx].crownId)
            self:onShowParticle1()
        end
    end
end

function CrownMainView:onLeftBtnClick(  )
    self.m_idx = self.crownManager.getLeftIdx(self.m_idx)
    self:updateView(self.m_idx)
end

function CrownMainView:onRightBtnClick(  )
    self.m_idx = self.crownManager.getRightIdx(self.m_idx)
    self:updateView(self.m_idx)
end

function CrownMainView:onClickEquipBtn(  )
    self.crownManager.equipCrown(self.crownManager.crown_list[self.m_idx].crownId)
end

function CrownMainView:onMoreButtonClick(  )
    local itemId = self.m_good_itemId
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(tostring(itemId))
    PopupViewController:call("addPopupView", view)
end

function CrownMainView:onShowParticle1()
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
function CrownMainView:onShowParticle2()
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
function CrownMainView:onShowParticle3()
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
function CrownMainView:onTipsButtonClick( )
    local view = Drequire("game.crown.CrownSkillAttributePopupView"):create(self.m_idx)
    PopupViewController:addPopupView(view)
end

function CrownMainView:onShowParticle4()
    self.m_parBarNode2:removeAllChildren()
    local par1 = ParticleController:call("createParticle", "long_shengji1")
    par1:setPosition(ccp(-200,0))
    self.m_parBarNode2:addChild(par1)

    local par2 = ParticleController:call("createParticle", "long_shengji2")
    par2:setPosition(ccp(0,10))
    self.m_parBarNode2:addChild(par2)

    local par3 = ParticleController:call("createParticle", "long_shengji3")
    par3:setPosition(ccp(200,0))
    self.m_parBarNode2:addChild(par3)

    local par4 = ParticleController:call("createParticle", "long_shengji4")
    par4:setPosition(ccp(0,-10))
    self.m_parBarNode2:addChild(par4)
end

function CrownMainView:onShowParticle5()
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

function CrownMainView:onAdvanceFailed()
    local scaleTo1 = cc.ScaleTo:create(0.2, 2)
    local scaleTo2 = cc.ScaleTo:create(0.3, 1)
    local seq = cc.Sequence:create(scaleTo1, scaleTo2)
    self.m_luckyMsg2Label:runAction(seq)--cc.Repeat:create(seq, 4)
    SoundController:call("playEffects", "city_complete")
end

function CrownMainView:onTipBtnClick()
    local upper_limit = self.crownManager.getCrownUpperLimitByClassAndId(self.crownManager.crown_list[self.m_idx].class, self.crownManager.crown_list[self.m_idx].crownId)
    if tostring(self.crownManager.crown_list[self.m_idx].lv) == upper_limit then --进阶锻造
        LuaController:call("showTipsView", getLang("5600243"), 2)
    else
        LuaController:call("showTipsView", getLang("5600242"), 2)
    end
end

function CrownMainView:onClickSel1Btn()
    -- body
    self.sel = 1
    self:updateView()
end

function CrownMainView:onClickSel2Btn()
    -- body
    self.sel = 2
    self:updateView()
end

return CrownMainView
