local DragonBattleNewObRecordView = class("DragonBattleNewObRecordView",
    function()
        return PopupBaseView:create()
    end
)

function DragonBattleNewObRecordView:create(param)
    local view = DragonBattleNewObRecordView.new()
    if view.newOBOpen then
        Drequire("game.dragonBattle.DragonBattleReportView_OB_ui"):create(view, 1)
    else
        Drequire("game.dragonBattle.DragonBattleReportView_ui"):create(view, 1)
    end
    if view:initView(param) then
        return view
    end
end

function DragonBattleNewObRecordView:ctor()
    self.ctl = require("game.dragonBattle.newOb.DragonBattleNewObController").getInstance()
    self.newOBOpen = self.ctl:isNewOBOpen()
end

function DragonBattleNewObRecordView:initView(param)
    if self:init(true, 0) then
        self:setHDPanelFlag(true)
        --self:call("setModelLayerDisplay", false)
        self.ipadLike = CCCommonUtilsForLua:isIosAndroidPad()

        CCLoadSprite:call("loadDynamicResourceByName", "dragon_building")

        if self.ipadLike then self:setScale(2) end

        self.param = param
        self.m_data = {}

        if self.param and self.param.buildName then
            if self.newOBOpen then
                local rate  = self.ctl:getBuildRateByPointId(tostring(self.param.index))
                local desc = self.ctl:getBuildDescByPointId(tostring(self.param.index))
                if rate > 0 then
                    self.ui.m_rateTxt:setString(getLang("9711001", tostring(rate)))
                else
                    self.ui.m_desTxt:setPositionY(90)
                end
                self.ui.m_desTxt:setString(desc)

                local pos = WorldController:call("getPointByIndex", self.param.index)
                local posStr = "(" .. pos.x .. "," .. pos.y .. ")"
                self.ui.m_titleText:setString(getLang("5200279", self.param.buildName .. posStr))
            else
                self.ui.m_titleText:setString(getLang("5200279", self.param.buildName))
            end
        else
            if self.newOBOpen then
                self.ui.m_introNode:setVisible(false)
                self.ui.m_listNode:setContentSize(cc.size(550, 480))
            end
            self.ui.m_titleText:setString(getLang("5200277"))
        end

        self.m_tableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab, cell) self:tableCellTouched(tab, cell) end, cc.TABLECELL_TOUCHED)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_listNode:addChild(self.m_tableView)

        local touchLayer = cc.Layer:create()
        self:addChild(touchLayer)

        local function touchHandle( eventType, x, y )
            -- print("touchHandle", eventType, x, y)
            if eventType == "began" then
                return self:onTouchBegan(x, y)
            elseif eventType == "moved" then
                
            else
                self:onTouchEnded(x, y)
            end
        end
        touchLayer:registerScriptTouchHandler(touchHandle)
        touchLayer:setTouchEnabled(true)
        touchLayer:setSwallowsTouches(false)

        local getCmd = require("game.command.OBReportCommand").create()
        getCmd:send()

        return true
    end

    return false
end

function DragonBattleNewObRecordView:refreshView(param)
    local isFromBuilding = false
    if nil ~= self.param and self.param.isFromBuilding == true then
        isFromBuilding = true
    end
    self.m_data = {}
    param = arrayToLuaTable(param)
    local tableLen = table.getn(param)
    for i=1,#param do
        if isFromBuilding == false then
            if tonumber(param[i].pointType) ~= 34 then
                table.insert(self.m_data, 1, param[i])
            end
        else
            if param[i].pointType ~= nil then
                -- 普通建筑
                if param[i].targetId ~= nil
                    and self.param.index ~= nil
                    and tonumber(param[i].targetId) == tonumber(self.param.index)
                    then
                    table.insert(self.m_data, 1, param[i])
                end
            end
        end
    end
    dump(self.m_data, "self.m_data")
    self.m_tableView:reloadData()
    if table.getn(self.m_data) == 0 then
        local label = cc.Label:createWithSystemFont(getLang("140376"), "Helvetica", 30)
        self.ui.m_listNode:addChild(label)

        local pSize = self.ui.m_listNode:getContentSize()
        label:setPosition(pSize.width / 2, pSize.height / 2)
        label:setColor(cc.c3b(255, 255, 255))
        label:setDimensions(pSize.width / 3 * 2, 0)
    end
end

function DragonBattleNewObRecordView:openBattleMail(param)
    if (param) then
        if self.inOtherView then

        else
            self:retain()
            PopupViewController:call("removePopupView", self)
            PopupViewController:call("pushPop", self, true)
            self:release()
        end
        MailController:call("getInstance"):call("openMailByData", param)
    end
end

function DragonBattleNewObRecordView:cellSizeForTable(tab, idx)
    return 550, 65
end

function DragonBattleNewObRecordView:tableCellAtIndex(tab, idx)
    if (idx >= #self.m_data) then
        return
    end

    local cell = tab:dequeueCell()
    if cell then
        local node = cell:getChildByTag(666)
        node:setData(self.m_data[idx + 1])
    else
        cell = cc.TableViewCell:create()
        local nodeFile = self.param and "game.dragonBattle.newOb.view.DragonBattleNewObRecordCell2" or "game.dragonBattle.newOb.view.DragonBattleNewObRecordCell1"
        local node = Drequire(nodeFile):create(self.m_data[idx + 1])
        node:setTag(666)
        cell:addChild(node)
    end
    
    return cell
end

function DragonBattleNewObRecordView:tableCellTouched(tab, cell)
    if (cell) then
        local node = cell:getChildByTag(666)
        if (node) then
            if tonumber(node.param.pointType) ~= 34 then
                local getCmd = require("game.command.OBReportDetailCommand").create()
                getCmd:putParam("id", CCInteger:create(node.id))
                getCmd.uid = tostring(node.id)
                getCmd.mailId = node.mailId
                getCmd:send()
            end
        end
    end
end

function DragonBattleNewObRecordView:numberOfCellsInTableView()
    return #self.m_data
end

function DragonBattleNewObRecordView:onEnter()
    if self.inOtherView then
        UIComponent:call("showPopupView", 1)
        local returnBtn = UIComponent:call("getInstance"):getProperty("m_popupReturnBtn")
        returnBtn:setVisible(false)
    end

    local function callback1(param) self:refreshView(param) end
    local handler1 = self:registerHandler(callback1)
    CCSafeNotificationCenter:call("registerScriptObserver", self, handler1, "dragonBattle.record")
    local function callback2(param) self:openBattleMail(param) end
    local handler2 = self:registerHandler(callback2)
    CCSafeNotificationCenter:call("registerScriptObserver", self, handler2, "dragonBattle.mail")
end

function DragonBattleNewObRecordView:onExit()
    CCSafeNotificationCenter:call("unregisterScriptObserver", self, "dragonBattle.record")
    CCSafeNotificationCenter:call("unregisterScriptObserver", self, "dragonBattle.mail")
end

function DragonBattleNewObRecordView:onTouchBegan(x, y)
    self.touchPoint = ccp(x, y)
    return true
end

function DragonBattleNewObRecordView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 20 then
        return
    end

    if not isTouchInside(self.ui.m_touchNode, x, y) then
        if self.inOtherView then
            self:removeFromParent(true)
        else
            PopupViewController:call("removePopupView", self)
        end
    end
end

function DragonBattleNewObRecordView:setInOtherView()
    self.inOtherView = true

    local winSize = cc.Director:getInstance():getIFWinSize()
    self:setAnchorPoint(ccp(0.5, 0.5))
    self:setPosition(winSize.width / 2, winSize.height / 2)
end

return DragonBattleNewObRecordView
