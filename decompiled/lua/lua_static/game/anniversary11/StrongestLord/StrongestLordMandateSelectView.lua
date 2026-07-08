local Utils = Drequire('game.formationTrain.utils.Utils')
local StrongestLordMandateSelectView = class("StrongestLordMandateSelectView", PopupBaseView)

function StrongestLordMandateSelectView:create() 
    local view = StrongestLordMandateSelectView.new()
    Drequire("game.anniversary11.StrongestLord.StrongestLordMandateSelectView_ui"):create(view, 1)
    if view:initView() == false then
        return nil
    end
    return view
end

function StrongestLordMandateSelectView:initView()
    self.m_desIndex = -1
    self.ctrl = require("game.anniversary11.StrongestLord.StrongestLordController2025").getInstance()
    
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnDig, getLang("52792805"))

    self.m_array = {}
    local array = self.ctrl:getChooseArray()
    local temp_array = nil
    for index, value in ipairs(array) do
        if index % 4 == 1 then
            temp_array = {}
        end
        local temp = {
            select = false,
            info = value,
        }
        table.insert(temp_array, temp)
        if index % 4 == 0 or index == #array then
            table.insert(self.m_array, temp_array)
        end
    end
    self.m_gridView = Utils.createTableView({parent = self.ui.m_nodeGrid, owner = self})
    self.m_gridView:reloadData()
    return true
end

function StrongestLordMandateSelectView:onEnter()
    registerScriptObserver(self, self.refreshSelect, "StrongestLordMandateSelectCell_onSelect")
    registerScriptObserver(self, self.reqSetTaskChooseCallback, "StrongestLordController2025_reqSetTaskChoose_callback")
end

function StrongestLordMandateSelectView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "StrongestLordMandateSelectCell_onSelect")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "StrongestLordController2025_reqSetTaskChoose_callback")
end

function StrongestLordMandateSelectView:refreshSelect(tbl)
    self.m_effectData = tbl
    for index, value in ipairs(self.m_array) do
        for index2, value2 in ipairs(value) do
            if value2.info.id ~= tbl.id then
                value2.select = false
            else
                self.m_select = value2
                if #tbl.array > 0 then
                    self.m_desIndex = tbl.index
                else
                    self.m_desIndex = -1
                end
            end
        end
    end
    local delayS = function()
        local oldOffset = self.m_gridView:getContentOffset()
        local oldContent = self.m_gridView:getContentSize()
        self.m_gridView:reloadData()
        local newContent = self.m_gridView:getContentSize()
        local newOffset = ccp(oldOffset.x, oldOffset.y - (newContent.height - oldContent.height))
        
        local maxOffset = self.m_gridView:maxContainerOffset()
        local minOffset = self.m_gridView:minContainerOffset()
        if newOffset.y > maxOffset.y then newOffset.y = maxOffset.y end
        if newOffset.y < minOffset.y then newOffset.y = minOffset.y end
        self.m_gridView:setContentOffset(newOffset)
    end
    performWithDelay(self.ui.m_nodeAct,delayS,0)
end

function StrongestLordMandateSelectView:tableCellAtIndex(tab, idx)
	local dataIdx = idx+1
	if dataIdx > #self.m_array then
		return
	end
	local cell = tab:dequeueCell()
	if not cell then
		cell = Drequire("game.anniversary11.StrongestLord.StrongestLordMandateSelectCell"):create()
	end
    cell:refreshCell(self, self.m_effectData, self.m_array[dataIdx], dataIdx)
	return cell
end

function StrongestLordMandateSelectView:numberOfCellsInTableView(tab)
	return #self.m_array
end

function StrongestLordMandateSelectView:cellSizeForTable(tab, idx)
    if self.m_desIndex == idx then
        return 640, 440
    end
	return 640, 200
end

function StrongestLordMandateSelectView:onClickBtnBack()
	PopupViewController:call("removePopupView", self)
end

function StrongestLordMandateSelectView:onSetClick()
    if not self.m_select then
        return
    end
    local groupName = self.m_select.info.group_name
    local log = "bestlord_tasks_premiumchoose_"..groupName
    LogController:sendUserBehaviorEvent("bestlord", 0, "", "", "", log)
    self.ctrl:reqSetTaskChoose(self.m_select.info.group)
end

function StrongestLordMandateSelectView:reqSetTaskChooseCallback()
    PopupViewController:call("removePopupView", self)
end

return StrongestLordMandateSelectView