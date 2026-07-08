

local SelectGiftChoiceView = class("SelectGiftChoiceView", function()
    return PopupBaseView:create()
end)
local SelectGiftChoiceCell = class("SelectGiftChoiceCell", function()
    return cc.Layer:create()
end)
SelectGiftChoiceView.__index =  SelectGiftChoiceView

function SelectGiftChoiceView:create(params)
    local view = SelectGiftChoiceView.new()
    Drequire("game.WelfareIntegrate.SelectedGift.SelectGiftChoiceView_ui"):create(view, 0)
    if view:initView(params) then
        return view
    end
    return false
end

function SelectGiftChoiceView:initView(params)
    self.ctrl = require("game.WelfareIntegrate.SelectedGift.SelectedGiftController").getInstance()
    self.initParams = params
    self.rewardData = params.rewardData or {}
    self.itemCellArr = {}
    self.chooseIndex = params.chooseIndex or 1
    self.itemStr = ""
    self.m_giftId = params.exchangeId
    self.itemIndex = params.itemIndex or 1
    self.groupIndex = params.groupIndex or 1

    self.ui.m_pLabelTitle:setString(getLang("177177"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("101274"))
    
    self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)
    local function touchHandle( eventType, x, y )
        print("touchHandle", eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        
        else
            self:onTouchEnded(x, y)
        end
    end
    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)

    self.m_tableView = cc.TableView:create(self.ui.m_infoList:getContentSize())
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(function(tab, idx)return self:cellSizeForTable(tab, idx)end,cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tableView:registerScriptHandler(function(tab, idx)return self:tableCellAtIndex(tab, idx)end,cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tableView:registerScriptHandler(function(tab)return self:numberOfCellsInTableView(tab)end,cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_tableView:registerScriptHandler(function(tab, cell)return self:tableCellTouched(tab, cell)end,cc.TABLECELL_TOUCHED)
    self.ui.m_infoList:addChild(self.m_tableView)
    self.m_tableView:reloadData()
    -- 滚动到默认选中项位置
    if self.chooseIndex > 2 then
        local cellHeight = 130
        local visibleHeight = self.ui.m_infoList:getContentSize().height
        local contentHeight = #self.rewardData * cellHeight
        local targetY = -(self.chooseIndex - 1) * cellHeight
        local minY = (contentHeight - visibleHeight)
        if minY > 0 then minY = 0 end
        if targetY < minY then targetY = minY end
        self.m_tableView:setContentOffset(cc.p(0, targetY))
    end
    self:refreshCellInfo(self.chooseIndex)
    return true
end

function SelectGiftChoiceView:refreshCellInfo(chooseIndex)
    self.chooseIndex = chooseIndex
    for index, node in ipairs(self.itemCellArr) do
        if index == chooseIndex then
            node:setSelectStatus(true)
            self.itemStr = node.itemStr
        else
            node:setSelectStatus(false)
        end
    end
end

function SelectGiftChoiceView:onEnter()
    gNotifierCenter:listen("MSG_GiftSELECTGIFT_CHOOSECHANGE", self.refreshCellInfo, self)
end

function SelectGiftChoiceView:onExit()
    gNotifierCenter:ignore("MSG_GiftSELECTGIFT_CHOOSECHANGE", self.refreshCellInfo, self)
end

function SelectGiftChoiceView:cellSizeForTable(table, idx)
    return 535, 130
end

function SelectGiftChoiceView:tableCellAtIndex(tab, idx)
	if idx >= #self.rewardData then return end

    local luaIndex  = idx +1 
	local itemData =  self.rewardData[luaIndex]
	local cell = tab:dequeueCell()
	if not cell then
		cell = SelectGiftChoiceCell:create() --默认为0
	end
    if self.itemCellArr[luaIndex] then
        self.itemCellArr[luaIndex] = {}
    end
    self.itemCellArr[luaIndex] = cell
	cell:refreshCell(itemData,luaIndex,self.chooseIndex)
	return cell
end

function SelectGiftChoiceView:numberOfCellsInTableView(table)
    return #self.rewardData or 0
end

function SelectGiftChoiceView:tableCellTouched(table, cell)
    if cell and cell.index then
        cell:onBtnClicked()
    end
end

function SelectGiftChoiceView:onOkBtnClick()
    self.ctrl:setChooseReward(self.m_giftId, self.itemIndex,self.chooseIndex)
    self.ctrl:reqGetReward()
    gNotifierCenter:trigger("MSG_SELECTGIFT_CHOOSEBACK",self.groupIndex)
    PopupViewController:call("removePopupView", self)
end

function SelectGiftChoiceView:onTouchBegan(x, y)
    return true
end

function SelectGiftChoiceView:onTouchEnded(x, y)
    if (not isTouchInside(self.ui.m_touchNode, x, y)) then
        PopupViewController:call("removePopupView", self) 
    end
end

------------------------AchievementTaskCell-----------------------------
function SelectGiftChoiceCell:create()
    local ret = SelectGiftChoiceCell.new()
    Drequire("game.WelfareIntegrate.SelectedGift.SelectGiftChoiceCell_ui"):create(ret)
    return ret
end
SelectGiftChoiceCell.__index = SelectGiftChoiceCell

function SelectGiftChoiceCell:refreshCell(info,luaIndex,chooseIndex)
    self.info = info
    self.index = luaIndex
    self.itemStr = luaIndex..";"..info.itemId..";"..info.num
    self.ui.m_iconNode:removeAllChildren()
    self.ui.m_boxNameLabel:setString("")
   
    local cellData = {itemId = self.info.itemId, num = self.info.num, type = 0}
    LibaoCommonFunc.createItemInfoShow(cellData, self.ui.m_iconNode, 75, self.ui.m_boxNameLabel, self.ui.m_numLabel)
    if self.info.name then 
        self.ui.m_boxNameLabel:setString(self.info.name)
    end
    if self.index == chooseIndex then
        self:setSelectStatus(true)
    else
        self:setSelectStatus(false)
    end
end

function SelectGiftChoiceCell:setSelectStatus(status)
    self.ui.m_yesSprite:setVisible(status)
    self.ui.m_chooseBg:setVisible(status)
    self.ui.m_notChooseBg:setVisible(not status)
end

function SelectGiftChoiceCell:onBtnClicked( )
    gNotifierCenter:trigger("MSG_GiftSELECTGIFT_CHOOSECHANGE",self.index,self.itemStr)
end

return SelectGiftChoiceView



