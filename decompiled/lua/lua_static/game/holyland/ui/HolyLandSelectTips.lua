HolyLandSelectTips = class("HolyLandSelectTips", PopupBaseView)

local emptyTipsData = {id=-2, dialogID=53108232}

function HolyLandSelectTips:create(selectedId, selectedCallback)
    local view = HolyLandSelectTips.new(selectedId, selectedCallback)
    Drequire("game.holyland.ui.HolyLandSelectTips_ui"):create(view, 0)
    return view
end

function HolyLandSelectTips:ctor(selectedId, selectedCallback)
    selectedId = selectedId or emptyTipsData.id
    self.selectedId = selectedId
    self.selectedCallback = selectedCallback

    local function onNodeEvent(event)
		if event == "enter" then
			CCLoadSprite:call("loadDynamicResourceByName", "HolyLand_face1")
            self:initView()
	    elseif event == "exit" then
			-- CCLoadSprite:call("releaseDynamicResourceByName", "HolyLand_face1")
	    end
	end

	self:registerScriptHandler(onNodeEvent)
    self:calcTipsCount()
end

function HolyLandSelectTips:calcTipsCount()
    local tipsData = HolyLandController.getInstance():getConfigModel():getTipsData()
    local count = 0
    for _,_ in pairs(tipsData) do
        count = count + 1
    end
    count = count + 1   -- 多出一个用于取消tips
    self.tipsCount = count
end

function HolyLandSelectTips:initView()
    self.ui.m_titleLabel:setString(getLang("53107887"))

    self.m_tableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.ui.m_listNode:addChild(self.m_tableView)
    self.m_tableView:reloadData()
end

function HolyLandSelectTips:onCloseButtonClick()
    self:onSelected(-1)
end

function HolyLandSelectTips:onSelected(selectedId)
    if self.selectedCallback then
        self.selectedCallback(selectedId)
    end
    self:closeSelf()
end

function HolyLandSelectTips:cellSizeForTable(tab, idx)
    return 533, 80
end

function HolyLandSelectTips:tableCellAtIndex(tab, idx)
    local tipsData = nil
    if idx == self.tipsCount - 1 then
        tipsData = emptyTipsData
    else
        tipsData = HolyLandController.getInstance():getConfigModel():getTipsDataByIndex(idx)
    end
    local cell = tab:dequeueCell()
    if not cell then
        cell = cc.Layer:create()
        cell.bg = CCLoadSprite:createSprite("shengyu_tips_bg.png")
        cell.bg:setScale(1.03)
        cell.bg:setAnchorPoint(0,0)
        cell.yes = CCLoadSprite:createSprite("shengyu_green_yes.png")
        cell.yes:setPosition(475, 40)
        cell.tip = cc.LabelTTF:create("", "Helvetica", 20)
        cell.tip:setFontFillColor(cc.c3b(0x51, 0x33, 0x13))
        cell.tip:setPosition(260,40)
        cell:addChild(cell.bg)
        cell:addChild(cell.yes)
        cell:addChild(cell.tip)

        local function touchHandle( eventType, x, y )
            if eventType == "began" then
                return isTouchInside(cell.bg, x, y)
            elseif eventType == "ended" then
                if isTouchInside(cell.bg, x, y) then
                    self.m_tableView:reloadData()
                    performWithDelay(self, function()
                        self:onSelected(cell.id)
                    end, 0.01)
                end
            end
            return false
        end
        
        cell:registerScriptTouchHandler(touchHandle)
        cell:setTouchEnabled(true)
        cell:setSwallowsTouches(false)
    end

    cell.id = tipsData.id
    cell.yes:setVisible(self.selectedId == tipsData.id)
    cell.tip:setString(getLang(tipsData.dialogID))
    return cell
end

function HolyLandSelectTips:numberOfCellsInTableView(tab)
    return self.tipsCount
end

return HolyLandSelectTips
