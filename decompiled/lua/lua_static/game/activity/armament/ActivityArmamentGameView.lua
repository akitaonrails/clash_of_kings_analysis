---
--- Created by pengzhou.
--- DateTime: 2018/4/18 下午3:10
---

local ActivityArmamentGameView = class("ActivityArmamentGameView",
    function()
        return PopupBaseView:create()
    end
)


function ActivityArmamentGameView:create(id)
    local view = ActivityArmamentGameView.new()
    Drequire("game.activity.armament.ActivityArmamentGameView_ui"):create(view, 0)
    if view:initView(id) == false then
        return nil
    end
    return view
end

function ActivityArmamentGameView:initView(id)

    self.m_id = id
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    --self:setTitleName(getLang("4249000")) -- 4249000=军备竞赛
    self.ui.m_titleTxt:setString(getLang("4249000")) -- 4249000=军备竞赛

    CCCommonUtilsForLua:setButtonTitle(self.ui.m_tagButon1, getLang("4249001")) -- 4249001=飞速发展
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_tagButon2, getLang("4249002")) -- 4249002=步步高升
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_tagButon3, getLang("4249003")) -- 4249003=最强联盟

    local xmlData = CCCommonUtilsForLua:getGroupByKey("new_server_activity")
    self.m_data = {}

    if xmlData then
        for k,v in pairs(xmlData) do
            if not self.m_data[v.index] then
                self.m_data[v.index] = {}
            end
            table.insert(self.m_data[v.index],v)
        end
    end

    for i, v in pairs(self.m_data) do
        table.sort(v, function(a, b)
            return tonumber(a.order) < tonumber(b.order)
        end)
    end

    self:initTable()
    self:setTab(1)
    self:initTouchLayer()
    self:initAD()
    self:update(0)
    return true
end

function ActivityArmamentGameView:initAD()
    self.ui.m_picNode:removeAllChildren()

    CCLoadSprite:call("doResourceByCommonIndex", 506, true)
    CCLoadSprite:call("loadDynamicResourceByName", "activity_res")

    local picFrame = CCLoadSprite:call("getSF", "acrivity_armament_ad.png")
    local pic = nil
    if picFrame then
        pic = cc.Sprite:createWithSpriteFrame(picFrame)
    else
        pic = CCLoadSprite:call("createSprite", "activity_ad_beiyong.png")
    end

    self.ui.m_picNode:addChild(pic)

    pic:setPosition(cc.p(0,0))
    pic:setAnchorPoint(ccp(0.5, 0.5))
    CCCommonUtilsForLua:setSpriteMaxSize(pic, 600, false)
end

function ActivityArmamentGameView:initTouchLayer()
    self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)

    local function touchHandle( eventType, x, y )
        MyPrint("touchHandle", eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)
end

function ActivityArmamentGameView:onTouchBegan(x, y)
    --Dprint("@@ ActivityArmamentGameView:onTouchBegan")
    local data = self.m_data[self.m_tab]
    if data then
        for k,v in ipairs(data) do
            local cell = self.m_tableView:cellAtIndex(k - 1)
            if cell then  -- 加个保护
                local itemId = cell:isTouched(x,y)
                if itemId then
                    if itemId then
                        local name = CCCommonUtilsForLua:call("getNameById", tostring(itemId))
                        local desc = CCCommonUtilsForLua:call("getPropById", tostring(itemId), "description")
                        desc = getLang(desc)

                        local scale = 1
                        if not self.m_descNode then
                            self.m_descNode = CommonItemDescNode:call("create", name, desc, false)
                            --if CCCommonUtilsForLua:isIosAndroidPad() then
                            --    self.m_descNode:setScale(2.4)
                            --    scale = 2.4
                            --end
                        end

                        self:addChild(self.m_descNode)
                        local p = self:convertToNodeSpace(cc.p(x,y))
                        if p.x - self.m_descNode:getContentSize().width * scale / 2 <= 0 then
                            p.x = self.m_descNode:getContentSize().width * scale / 2 + 40
                        end

                        if p.x + self.m_descNode:getContentSize().width * scale  / 2 >= self:getContentSize().width then
                            p.x = self:getContentSize().width - self.m_descNode:getContentSize().width * scale  / 2 - 40
                        end

                        self.m_descNode:setPosition(p)
                        return true
                    end
                end
            end
        end
    end


    return false
end

function ActivityArmamentGameView:onTouchMoved(x, y)

end

function ActivityArmamentGameView:onTouchEnded(x, y)
    if self.m_descNode then
        self.m_descNode:removeFromParent()
        self.m_descNode = nil
    end
end

function ActivityArmamentGameView:initTable()
    local extH = self:getExtendHeight()

    local tableSize = self.ui.m_pTableContent:getContentSize()

    tableSize.height = tableSize.height + extH
    self.ui.m_pTableContent:setContentSize(tableSize)
    self.ui.m_pTableContent:setPositionY(self.ui.m_pTableContent:getPositionY())


    self.m_tableView = cc.TableView:create(tableSize)
    self.ui.m_pTableContent:addChild(self.m_tableView)

    local cellSizeForTable = function(tab, idx)
        return self:cellSizeForTable(tab, idx)
    end
    local tableCellAtIndex = function(tab, idx)
        return self:tableCellAtIndex(tab, idx)
    end
    local numberOfCellsInTableView = function(tab)
        return self:numberOfCellsInTableView(tab)
    end

    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(cellSizeForTable,cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tableView:registerScriptHandler(numberOfCellsInTableView,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_tableView:registerScriptHandler(tableCellAtIndex,cc.TABLECELL_SIZE_AT_INDEX)

    self.ui.m_pTableContent:addChild(self.m_tableView)

end

function ActivityArmamentGameView:cellSizeForTable(view, idx)
    return 590, 100
end

function ActivityArmamentGameView:tableCellAtIndex(view, idx)
    idx = idx+1
    local data = self.m_data[self.m_tab]
    if idx > #data then
        return nil
    end
    local cell = view:dequeueCell()
    if cell ~= nil then
        cell:setData(data[idx])
    else
        cell = Drequire("game.activity.armament.ActivityArmamentGameCell"):create(data[idx])
    end
    return cell
end

function ActivityArmamentGameView:numberOfCellsInTableView(view, idx)
    if self.m_data[self.m_tab] then
        return #self.m_data[self.m_tab]
    end
    return 0
end

function ActivityArmamentGameView:setTab(idx)
    self.ui.m_tagButon1:setEnabled( not (1 == idx) )
    self.ui.m_tagButon2:setEnabled( not (2 == idx) )
    self.ui.m_tagButon3:setEnabled( not (3 == idx) )

    self.m_tab = tostring(idx)
    self.m_tableView:reloadData()

    if self.m_data[self.m_tab] and #self.m_data[self.m_tab] > 0 then

        local desc = self.m_data[self.m_tab][1].desc

        self.ui.m_desLabel:setString(getLang(desc))
    end

    self:checkRewardId()

    if 1 == idx or 3 == idx then
        self.ui.m_titleLabel1:setString(getLang("170008")) -- 170008=排名
        self.ui.m_titleLabel2:setString(getLang("102139")) -- 102139=奖励
    else
        self.ui.m_titleLabel1:setString(getLang("151439")) -- 151439=战力
        self.ui.m_titleLabel2:setString(getLang("102139")) -- 102139=奖励
    end
end

function ActivityArmamentGameView:onEnter()
    UIComponent:call("getInstance"):call("showPopupView", 1)
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
    self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
end

function ActivityArmamentGameView:onExit()
    if self.m_entryId then
        self:getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
end

function ActivityArmamentGameView:update(dt)
    local obj = ActivityController:call("getInstance"):call("getActObj", self.m_id)
    if (not obj) then
        return
    end
    self.ui.m_timeLabel:setString(obj:call("getGameTickStr"))

end

function ActivityArmamentGameView:checkRewardId()

    local rewardArr = {}

    if self.m_data[self.m_tab] and #self.m_data[self.m_tab] > 0 then

        for k, v in ipairs(self.m_data[self.m_tab]) do
            local reward = v.reward

            local rwd = GlobalData:call("getCachedRewardData", reward)
            local rwdData = arrayToLuaTable(rwd)
            if #rwdData == 0 then
                table.insert(rewardArr,reward)
            end
        end
    end

    if #rewardArr > 0 then
        GlobalData:call("shared"):call("requestMultiRewardData", rewardArr)
    end
end

function ActivityArmamentGameView:onTagButton1Click(pSender, event)
    self:setTab(1)
end

function ActivityArmamentGameView:onTagButton2Click(pSender, event)
    self:setTab(2)
end

function ActivityArmamentGameView:onTagButton3Click(pSender, event)
    self:setTab(3)
end

function ActivityArmamentGameView:onTButtonClick(pSender, event)
    YesNoDialog:call("show", getLang("4249024"))
end

function ActivityArmamentGameView:onHelpButtonClick(pSender, event)
    FaqHelper:call("getInstance"):call("showSingleFAQ", "45291")
end


return ActivityArmamentGameView