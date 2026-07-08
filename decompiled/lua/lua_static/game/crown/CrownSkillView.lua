local CrownSkillView = class("CrownSkillView", 
    function()
        return PopupBaseView:create()            
    end
)

function CrownSkillView:create(slot, idx)
    local ret = CrownSkillView.new()
    if ret:initView(slot, idx) == false then
      return nil
    end
    return ret
end

function CrownSkillView:initView(slot, idx)
    if (self:init(true, 0) == false) then
        return false
    end

    self:setHDPanelFlag(true)

    self.m_slot = tonumber(slot)
    -- self.m_crownId = crownId
    self.crownManager = require("game.crown.CrownManager")
    self.m_idx = idx
    MyPrint("CrownSkillView:initView", self.m_idx)
    local proxy = cc.CCBProxy:create()
    local ccbiUrl = "CrownSkillView.ccbi"
    local tmpCCB = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(tmpCCB)
    if CCCommonUtilsForLua:isIosAndroidPad() then
        tmpCCB:setScale(2.0)
    end
    self:setContentSize(CCDirector:sharedDirector():getIFWinSize())
    -- self:call("setModelLayerOpacity",100)

    CCCommonUtilsForLua:setButtonTitle(self.m_upBtn, getLang("5600025"))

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

    self.m_title2Label:setString(getLang("5600025"))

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
    self:updateView()
    
    return true
end

function CrownSkillView:addPropTitle(propTitle, curY)
    local title1 = cc.Label:createWithSystemFont(propTitle, "Helvetica", 20, cc.size(0,0))
    title1:setColor(cc.c3b(236, 220, 170))
    title1:setAnchorPoint(cc.p(20, 0))
    title1:setPosition(ccp(0, curY))
    self.m_scrollView:addChild(title1)
end

function CrownSkillView:updateView()
    -- self.m_upBtn:setTouchEnabled(true)
    -- local skillData = self.crownManager.getCurrentSkillData(self.m_slot, self.m_crownId)
    local skillData = self.crownManager.crown_list[self.m_idx].skills[self.m_slot]
    local success_rate = 0
    if skillData then
        success_rate = tonumber(skillData.success_rate)
        self.m_skillLabel:setString(getLang(skillData.name))
    else
        return
    end
    MyPrint("CrownSkillView:updateView", self.crownManager.crown_list[self.m_idx].skills[self.m_slot].unlock, self.m_idx, self.m_slot)
    CCCommonUtilsForLua:setButtonTitle(self.m_upBtn, getLang("5600025"))
    if skillData.nextName == nil then
        self.m_upBtn:setEnabled(false)
    else
        self.m_upBtn:setEnabled(true)
    end
    if tonumber(skillData.unlock) == 1 then 
        self.m_upBtn:setEnabled(false)
        CCCommonUtilsForLua:setButtonTitle(self.m_upBtn, getLang("5600230", skillData.unlock_class))
    else
        self.m_upBtn:setEnabled(true)
    end
    local rate = success_rate / 100 
    self.m_toolmsgLabel:setString( getLang("5600018", tostring(rate).."%") )

    self.m_scrollView:getContainer():removeAllChildren()
    local curY = 0
    local desc = ""
    local values = ""
    local propTitle = ""
    local goods = ""
    -- local skillNextData = self.crownManager.getNextSkillData(self.m_slot, self.m_crownId)

    if skillData then
        desc = skillData.maxDesc
        values = skillData.maxValue
        propTitle = getLang("5600228")
    end
    if desc ~= "" then --显示最大等级属性
        local propNode1 = self.crownManager.makeEffectMsgNode(desc, values)
        propNode1:setPosition(ccp(0,curY))
        self.m_scrollView:addChild(propNode1)
        curY = curY + propNode1:getContentSize().height
        self:addPropTitle(propTitle, curY)
        curY = curY + 30
    end

    local skillNextData = self.crownManager.crown_list[self.m_idx].skills[self.m_slot]
    local haveNext = self.crownManager.crown_list[self.m_idx].skills[self.m_slot].nextDesc
    if haveNext then
        desc = skillNextData.nextDesc
        values = skillNextData.nextValue
        propTitle = getLang("5600028", getLang(skillNextData.nextName))
    else
        self.m_upBtn:setEnabled(false)
    end
    if desc ~= "" then --显示下一等级属性
        local propNode1 = self.crownManager.makeEffectMsgNode(desc, values)
        propNode1:setPosition(ccp(0,curY))
        self.m_scrollView:addChild(propNode1)
        curY = curY + propNode1:getContentSize().height
        self:addPropTitle(propTitle, curY)
        curY = curY + 30
    end

    desc = skillData.desc
    values = skillData.value
    propTitle = getLang("5600027", getLang(skillData.name))
    goods = skillData.goods
    if desc ~= "" then --当前等级属性
        local propNode1 = self.crownManager.makeEffectMsgNode(desc, values)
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
        self.m_scrollView:setTouchEnabled(false)
    else
        self.m_scrollView:setTouchEnabled(true)
    end
    self.m_scrollView:setContentOffset(CCPoint(0, viewSize.height - curY))

    self.m_toolEnough = true
    if goods ~= "" then
        local goodsTab = string.split(goods, ";")
        if #goodsTab >= 2 then
            local itemId = goodsTab[1]
            local itemNum = goodsTab[2]
            CCCommonUtilsForLua:call("createGoodsIcon", tonumber(itemId), self.m_iconNode, CCSizeMake(80, 80))
            local nameToolStr = getLang(CCCommonUtilsForLua:call("getPropById", tostring(itemId), "name"))
            self.m_toolLabel:setString(getLang("5600227", nameToolStr, tostring(itemNum)))
            -- self.m_toolmsgLabel:setString(getLang("5600009"))
            self.m_good_itemId = itemId
            self.m_good_need = tonumber(itemNum)

            local tinfo = ToolController:call("getToolInfoForLua", tonumber(itemId))
            if tinfo then
                local count = tinfo:call("getCNT")
                self.m_iconNumLabel:setString(tostring(count))
                if count < tonumber(itemNum) then
                    self.m_toolEnough = false
                end
            end
        end
        CCCommonUtilsForLua:setButtonTitle(self.m_moreButton, getLang("5600229"))
    end

    self:onUpdateSkill()

end

function CrownSkillView:onUpdateSkill()
    self.m_cellVec = {}
    self.m_scrollSkillView:getContainer():removeAllChildren()
    local node = cc.Node:create()
    local curX = 0
    for i=1,10 do
        local slot = i
        if self.crownManager.crown_list[self.m_idx].skills[slot] then
            local skillData = self.crownManager.crown_list[self.m_idx].skills[slot]
            local cell, lvCell = self:onMakeSkill(skillData.icon, slot, skillData.curLv, skillData.maxLv)
            cell:setPosition(ccp(curX, 0))
            lvCell:setPosition(ccp(curX, 0))
            self.m_scrollSkillView:addChild(cell)
            node:addChild(lvCell)
            self.m_cellVec[i] = cell
            curX = curX+110
        else
            break
        end
    end
    local selSpr = CCLoadSprite:call("createSprite", "K_touxiangkuang02.png")
    CCCommonUtilsForLua:call("setSpriteMaxSize", selSpr, 100, true)
    selSpr:setAnchorPoint(ccp(0,0))
    if self.m_cellVec[self.m_slot] then
        selSpr:setPosition(self.m_cellVec[self.m_slot]:getPosition())
    else
        selSpr:setPosition(ccp(0, 0))
    end
    local limitWidth = self.m_propListNode:getContentSize().width
    local curPOSX = selSpr:getPositionX() + 110
    if curPOSX >= limitWidth then
        local lastPosx = limitWidth - curPOSX - 60
        -- if lastPosx < (limitWidth-curX) then
        --     lastPosx = limitWidth-curX
        -- end
        self.m_scrollSkillView:setContentOffset(CCPoint(lastPosx , 0))
    end
    self.m_scrollSkillView:addChild(selSpr)
    self.m_scrollSkillView:addChild(node)
    self.m_selSpr = selSpr
    self.m_scrollSkillView:setContentSize(cc.size(curX, 110))
end

function CrownSkillView:onMakeSkill(skillId, slot, curLv, maxLv)
    local node = cc.Node:create()
    local iconStr = self.crownManager.crown_list[self.m_idx].skills[slot].icon..".png"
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

function CrownSkillView:removeWaitInterface()
    if self.waitInterface then
        self.waitInterface:call("remove")
        self.waitInterface = nil
    end
end

function CrownSkillView:onEnter()
    self:setTouchEnabled(true)
    local function callback1() self:updateView() end
    local function callback2() self:removeWaitInterface() end
    local handler1 = self:registerHandler(callback1)
    local handler2 = self:registerHandler(callback2)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "crown.resp")
    CCSafeNotificationCenter:registerScriptObserver(self, handler2, "crown.remove")
end

function CrownSkillView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "crown.resp")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "crown.remove")
    self:setTouchEnabled(false)
end

function CrownSkillView:onTouchBegan(x, y)
    self.m_touchPoint = ccp(x,y)
    return true
end

function CrownSkillView:onTouchEnded(x, y)
    if (isTouchInside(self.m_buildBG, x, y)) then
        if isTouchInside(self.m_skillListNode, x, y) then
            for i,v in ipairs(self.m_cellVec) do
                if isTouchInside(v, x, y) then
                    self.m_selSpr:setPosition(v:getPosition())
                    self.m_slot = i
                    self:updateView()
                    break
                end
            end
        end
    elseif math.abs(self.m_touchPoint.x - x) < 20 then
        self:call("closeSelf")
    end
end

function CrownSkillView:onClickUpBtn()
    if self.m_toolEnough==false then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102198"))
        return
    else
        local unlock_class = 9
        local skillData = self.crownManager.crown_list[self.m_idx].skills[self.m_slot]
        if skillData then
            unlock_class = tonumber(skillData.unlock_class)
        end
        MyPrint("CrownSkillView:onClickUpBtn", unlock_class, self.crownManager.crown_list[self.m_idx].class)
        if unlock_class > tonumber(self.crownManager.crown_list[self.m_idx].class) then
            local nameDialog = self.crownManager.getCrownNameByClassAndId(self.crownManager.crown_list[self.m_idx].class, self.crownManager.crown_list[self.m_idx].crownId)
            local nameStr = getLang(nameDialog)
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("5600029", nameStr))
            return
        else
            self.waitInterface = GameController:call("showWaitInterface1", self.m_upBtn)
            local tinfo = ToolController:call("getToolInfoForLua", tonumber(self.m_good_itemId))
            if tinfo then
                local count = tinfo:call("getCNT")
                if count >= self.m_good_need then
                    tinfo:call("setCNT", count-self.m_good_need)
                end
            end
            self.crownManager.upgradeSkill(self.m_slot, tonumber(self.crownManager.crown_list[self.m_idx].crownId))
            self:onShowParticle()
        end
    end
end

function CrownSkillView:onMoreButtonClick(  )
    local itemId = self.m_good_itemId
    local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
    PopupViewController:call("addPopupView", ItemGetMethodView:create(tonumber(itemId)))
end

function CrownSkillView:onShowParticle()
    self.m_selSpr:removeAllChildren()
    for i = 1, 8, 1 do
        local particle = ParticleController:call("createParticle", "CrownDown_"..i)
        particle:setPosition(ccp(50,50))
        particle:setScale(0.7)
        self.m_selSpr:addChild(particle)
    end
    SoundController:call("playEffects", "city_complete")
end

return CrownSkillView