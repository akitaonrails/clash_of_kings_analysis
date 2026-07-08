-- 天空之境战力详情界面
local TheHeavensFightPowerView = class("TheHeavensFightPowerView",
	function()
		return PopupBaseView:create()
	end
)
TheHeavensFightPowerView.__index = TheHeavensFightPowerView

function TheHeavensFightPowerView:create(params)
	local view = TheHeavensFightPowerView.new()
	Drequire("game.TheHeavens.TheHeavensFightPowerView_ui"):create(view, 0)
	if view:initView(params) then
		return view
	else
		return nil
	end
end

function TheHeavensFightPowerView:initView(params)
	self.thCtrl = require("game.TheHeavens.TheHeavensController").getInstance()

	local list_size = self.ui.m_infoList:getContentSize()
    self.m_tabView = cc.TableView:create(list_size)
    self.m_tabView:setTag(1234)
    self.m_tabView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tabView:setDelegate()
    self.m_tabView:registerScriptHandler(function(table, cell) self:tableCellTouched(table, cell)           end, cc.TABLECELL_TOUCHED)
    self.m_tabView:registerScriptHandler(function(table, idx)  return self:cellSizeForTable(table, idx)     end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tabView:registerScriptHandler(function(table)       return self:numberOfCellsInTableView(table)  end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.m_tabView:registerScriptHandler(function(table, idx)  return self:tableCellAtIndex(table, idx)     end, cc.TABLECELL_SIZE_AT_INDEX)
	self.ui.m_infoList:addChild(self.m_tabView, 1)
	
	self.updataIdx = 0
	self.showStatus = 0

	self:sendCmdGetData()

	self.m_arrInfo = {
		{subData={1,2,3,4,5,6,7,8,9}, showType=0},
		{subData={1,2}, showType=0},
		{subData={1,2,3,4}, showType=0},
		{subData={1,2,3,4,5,6}, showType=0}
	}
	self.m_tabView:reloadData()

	return true
end

-- TableView
function TheHeavensFightPowerView:cellSizeForTable(table, idx)
	local width, height = 640, 95
	if idx < #self.m_arrInfo then
		local data = self.m_arrInfo[idx+1]
		if data.showType == 1 then
			local data = self.m_arrInfo[idx+1]
			width, height = 640, 50 * #data.subData + 95 + 20
		end
	end
	return width, height
end

function TheHeavensFightPowerView:tableCellAtIndex(table, idx)
    if idx >= #self.m_arrInfo then
        return nil
    end
    
    local cell = table:dequeueCell()
    if idx < #self.m_arrInfo then
        local data = self.m_arrInfo[idx+1]

        if cell then
            cell:setData(data, idx)
        else
            cell = Drequire("game.TheHeavens.TheHeavensFightPowerCell"):create(data, idx)
        end
    end
    return cell
end

function TheHeavensFightPowerView:tableCellTouched(table, cell)
	if cell and cell.info then
		self.updataIdx = cell.idx + 1
		self.showStatus = 1 - atoi(cell.info.showType)
        self:refreshNode()
    end
end

function TheHeavensFightPowerView:numberOfCellsInTableView(table)
    return #self.m_arrInfo
end

function TheHeavensFightPowerView:refreshNode()
	if self.updataIdx > 0 and self.updataIdx <= #self.m_arrInfo then
		for k, v in ipairs(self.m_arrInfo) do 
			if k == self.updataIdx then
				v.showType = self.showStatus
			else
				v.showType = 0
			end
		end
		self.m_tabView:reloadData()
	end
end

function TheHeavensFightPowerView:sendCmdGetData()
	self.thCtrl:requestPowerInfo()
end


function TheHeavensFightPowerView:onEnter()
	registerScriptObserver(self, self.updateView, "MsgTheHeavensPowerInfoCommand")
end

function TheHeavensFightPowerView:onExit()
	unregisterScriptObserver(self, "MsgTheHeavensPowerInfoCommand")
end

function TheHeavensFightPowerView:updateView(params)
	local tbl = dictToLuaTable(params)
	-- dump(tbl, "TheHeavensFightPowerView:updateView", 10)
end

function TheHeavensFightPowerView:onPopupReturnClick()
	PopupViewController:call("removePopupView", self)
end

return TheHeavensFightPowerView
