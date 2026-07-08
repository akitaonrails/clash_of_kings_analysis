local integrateUpDirectView = class("integrateUpDirectView", cc.Layer)

function integrateUpDirectView:ctor(viewSize)
    Drequire("game.WelfareIntegrate.upgradeDirect.integrateUpDirectView_ui"):create(self, 0, viewSize)
    self.mgr = require("game.WelfareIntegrate.upgradeDirect.integrateUpDirectMgr").getInstance()
    
    self.lazyInitTab1 = true
    self.lazyInitTab2 = true
    self.tab = 1
    self.itemEnough = false

    local actObj = ActivityController:call("getActObj", self.mgr.actId) 
    if actObj then
       self.endTime = actObj:getProperty("endTime")
	end

    if self.mgr:isMultiSelect() then
        -- self.ui.m_pic:setOpacity(128)
        -- self.ui.m_pic:setVisible(false)
        self.ui.m_seleceNode:setVisible(true)
        self:initSelectNode()
    else
        self.ui.m_seleceNode:setVisible(false)
    end

    self:refreshView()
end

function integrateUpDirectView:initSelectNode()
    for index, actData in ipairs(self.mgr.activityArray) do
        if index < 4 then
            -- local configData = self.mgr:getConfigData(actData.type)
            -- local iconPath = string.format("%s.png", configData.icon)
            -- CCCommonUtilsForLua:call("setButtonSprite", self.ui["m_btn" .. index], iconPath) 
            self["onClickBtn" .. index] = function() self:changeTab(index) end
        
            if atoi(actData.complete) == 1 then
                self.ui["m_sNode" .. index]:setVisible(true)
            else
                self.ui["m_sNode" .. index]:setVisible(false)
            end

            if self.mgr.actType == actData.type then
                self.ui["m_yesSp" .. index]:setVisible(true)
            else
                self.ui["m_yesSp" .. index]:setVisible(false)
            end
        end
    end
end

function integrateUpDirectView:changeTab(index)
    self.mgr:changeUpdirectAct(index)

    self.ui.m_listNode1:removeAllChildren()
    self.ui.m_listNode2:removeAllChildren()

    self.lazyInitTab1 = true
    self.lazyInitTab2 = true
    self.itemEnough = false

    for j = 1, 3 do
        self.ui["m_yesSp" .. j]:setVisible(false)
    end
    self.ui["m_yesSp" .. index]:setVisible(true)
    
    self:refreshView()
end

function integrateUpDirectView:refreshView()
    self.configData = self.mgr:getConfigData()

    local pic = self.configData.pic
    local sf = CCLoadSprite:call("loadResource", pic .. ".png")
    if sf and not self.picInit then
        self.ui.m_pic:setSpriteFrame(sf)
        self.picInit = true
    end

    local panel_name = splitString(self.configData.panel_name, "|")
    for index, dialog in ipairs(panel_name) do
        local btnKey = "m_pageBtn" .. index
        if self.ui[btnKey] then
            CCCommonUtilsForLua:setButtonTitle(self.ui[btnKey], getLang(dialog))
        end
    end

    self.panel_des = splitString(self.configData.panel_des, "|")
    -- self.panel_des = {"4250126", "4250126"}
    self.panel_para = splitString(self.configData.panel_des_para, "|")

    if self.tab == 1 then
        self:onClickPage1()
    else
        self:onClickPage2()
    end
end

function integrateUpDirectView:initTab1()
    --创建描述
    local viewSize = self.ui.m_listNode1:getContentSize()
    
    local scrollView= cc.ScrollView:create()
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(0, 0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_listNode1:addChild(scrollView)  

    local desc = self.panel_des[1]
    local para1 = splitString(self.panel_para[1], ";")
    local desLabel = cc.Label:createWithSystemFont(getLang(desc, unpack(para1)), "Helvetica", 18, cc.size(viewSize.width, 0))
    desLabel:setColor(cc.c3b(255, 255, 255))
    desLabel:setAnchorPoint(ccp(0, 0))
    desLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
    desLabel:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
    scrollView:addChild(desLabel)

    local size = desLabel:getContentSize()
    scrollView:setContentSize(size)
    scrollView:setContentOffset(ccp(0, viewSize.height - size.height))

    if size.height < viewSize.height then
        scrollView:setTouchEnabled(false)
    end

    if self.mgr.complete then
        self.ui.m_upBtn:setEnabled(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_upBtn, getLang("160656"))
    else
        self.ui.m_upBtn:setEnabled(true)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_upBtn, getLang("52237506"))
    end

    self:refreshItem()
end

function integrateUpDirectView:refreshItem()
    local itemId = self.mgr.itemId
    LibaoCommonFunc.createDataItemTouchNode(
        {
            itemData = {
                            type = 0,
                            itemId = atoi(itemId),
                        },
            iconNode = self.ui.m_itemNode,
            iconSize = 38,
            beTouch = true,
        }
    )

    local tInfo = ToolController:call("getToolInfoForLua", self.mgr.itemId)
    if tInfo then
        local cnt = tInfo:call("getCNT")
        self.ui.m_itemText:setString(getLang("180037", cnt, self.mgr.itemNum))
        
        local size = self.ui.m_itemText:getContentSize()
        local x = self.ui.m_itemText:getPositionX()
        self.ui.m_itemNode:setPositionX(x - size.width / 2  - 28)

        if cnt < self.mgr.itemNum then
            self.itemEnough = false
            self.ui.m_itemText:setColor(cc.c3b(255, 35, 35))
        else
            self.itemEnough = true
            self.ui.m_itemText:setColor(cc.c3b(132, 233, 170))
        end
    end
end

function integrateUpDirectView:onClickPage1()
    self.ui.m_pageBtn1:setEnabled(false)
    self.ui.m_pageBtn2:setEnabled(true)

    self.ui.m_tab1Node:setVisible(true)
    self.ui.m_tab2Node:setVisible(false)

    if self.lazyInitTab1 then
        self:initTab1()
        self.lazyInitTab1 = false
    end

    self.tab = 1
end

function integrateUpDirectView:initTab2()
    local nodeFile = self.mgr:getDesNodeFile()
    local size = self.ui.m_listNode2:getContentSize()
    local para2 = self.panel_para[2] and splitString(self.panel_para[2], ";") or {}
    local desc2 = ""
    if self.panel_des[2] then
        desc2 = getLang(self.panel_des[2], unpack(para2))
    end
    local node = Drequire(nodeFile).new(size, desc2, self.mgr)
    self.ui.m_listNode2:addChild(node)
end

function integrateUpDirectView:onClickPage2()
    self.ui.m_pageBtn1:setEnabled(true)
    self.ui.m_pageBtn2:setEnabled(false)

    self.ui.m_tab1Node:setVisible(false)
    self.ui.m_tab2Node:setVisible(true)

    if self.lazyInitTab2 then
        self:initTab2()
        self.lazyInitTab2 = false
    end

    self.tab = 2
end

function integrateUpDirectView:updatePerSec(dt)
    if self.endTime then    
        local nowTime = getWorldTime()
        local remain = self.endTime - nowTime
        if remain > 0 then
            self.ui.m_timeText:setString(getLang("41576279", format_time(remain)))

            if not self.adjust then
                local size = self.ui.m_timeText:getContentSize()
                local x = self.ui.m_timeText:getPositionX()
                self.ui.m_timeText:setPositionX(x - size.width)
                self.ui.m_timeBg:setPreferredSize(cc.size(size.width + 18, 28))
                self.ui.m_timeBg:setColor(cc.c3b(0, 0, 0))
                self.adjust = true
            end
        else
            self.ui.m_timeText:setString(getLang("41576280"))
        end
    end
end

function integrateUpDirectView:onEnter()
    registerScriptObserver(self, self.refreshItem, PAYMENT_COMMAND_RETURN)
    self:updatePerSec(1)
    self.entry = self:getScheduler():scheduleScriptFunc(function(dt) self:updatePerSec(dt) end, 1, false)
end

function integrateUpDirectView:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entry)
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
end

function integrateUpDirectView:onClickUp()
    if self.itemEnough == false then
        local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(self.mgr.itemId)
        PopupViewController:call("addPopupView", view)
        return
    end

    local function confirm() self.mgr:upgradeDirect() end
    YesNoDialog:show(getLang("52237514"), confirm)
end

return integrateUpDirectView