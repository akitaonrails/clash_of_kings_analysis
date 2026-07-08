-- 世界杯S4冠军场战绩界面
local S4ChampionRecordView = class("S4ChampionRecordView",
	function()
		return PopupBaseView:create()
	end
)
S4ChampionRecordView.__index = S4ChampionRecordView

function S4ChampionRecordView:create(phase)
	local view = S4ChampionRecordView.new()
	Drequire("game.dragonWorldCup.S4.Against.S4ChampionRecordView_ui"):create(view, 0)
	if view:initView(phase) then
		return view
	else
		return nil
	end
end

function S4ChampionRecordView:initView(phase)
	self.phase = phase or 1
	self.dwcs4Ctrl = require("game.dragonWorldCup.S4.DragonWorldCupS4Controller").getInstance()
	self.m_tab = 0
	self.m_subTab = 0
	self.m_data = {}
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnLeft, getLang("10200422", self.dwcs4Ctrl.allPlayerNum))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnRight, getLang("10200422", self.dwcs4Ctrl.allPlayerNum/2))
	self:setMainTabView(self.phase)
	
	return true
end

function S4ChampionRecordView:sendCmdGetData(type, group)
	utils.requestServer('worldcup.table', 
	{
	   {"type",CCInteger:create(group)},
	}, nil, function ( tbl )
		-- dump(tbl, "worldcup.table", 10)
		self:getShowData(tbl, type)
		self.ui:setTableViewDataSource("m_listTableView" .. type, self.m_data)
	end )
end

function S4ChampionRecordView:getShowData(tbl, type)
	self.m_data = {}
	for k, v in ipairs(tbl.match or {}) do
		v.type = type
		table.insert( self.m_data, #self.m_data+1, v)
	end
end

function S4ChampionRecordView:onEnter()
	UIComponent:call("showPopupView", 1)
	registerScriptObserver(self, self.updateView, "S4ChampionRecordView")
end

function S4ChampionRecordView:onExit()
	unregisterScriptObserver(self, "S4ChampionRecordView")
end

function S4ChampionRecordView:updateView()
    
end

function S4ChampionRecordView:setMainTabView(tab)
	if tab == self.m_tab then 
		return
	end
	self.m_tab = tab
	self.ui.m_btnLeft:setEnabled(self.m_tab == 2)
	self.ui.m_btnRight:setEnabled(self.m_tab == 1)
	self.ui.m_btnDetail:setVisible(self.m_tab == 1)
	self.ui.m_layerTab1:setVisible(self.m_tab == 1)
	self.ui.m_layerTab2:setVisible(self.m_tab == 2)
	self.ui.m_layerTab3:setVisible(true)
	if self.m_tab == 1 then
		for k=1, 8 do
			CCCommonUtilsForLua:setButtonTitle(self.ui["m_btnSub" .. k], self.dwcs4Ctrl:getGroupStrByIndex(k))
			self.ui["m_btnSub" .. k]:setVisible(k<=self.dwcs4Ctrl.groupNum)
		end
	else
		for k=1, 8 do
			self.ui["m_btnSub" .. k]:setVisible(k<=4)
		end
		local str = string.format( "%d-%d",self.dwcs4Ctrl.allPlayerNum / 2, self.dwcs4Ctrl.allPlayerNum / 4)
		CCCommonUtilsForLua:setButtonTitle(self.ui["m_btnSub1"],  str )
		CCCommonUtilsForLua:setButtonTitle(self.ui["m_btnSub2"], getLang("10200402"))
		CCCommonUtilsForLua:setButtonTitle(self.ui["m_btnSub3"], getLang("10200403"))
		CCCommonUtilsForLua:setButtonTitle(self.ui["m_btnSub4"], getLang("10200436"))
	end
	self.m_subTab = 0
	self:setSubTabView(1)
	self:sendCmdGetData(tab, 1)
end

function S4ChampionRecordView:onBtnLeft()
	self:setMainTabView(1)
end

function S4ChampionRecordView:onBtnRight()
	if self.phase == 1 then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("624027"))
		return
	end
	self:setMainTabView(2)
end

function S4ChampionRecordView:setSubTabView(tab)
	if tab == self.m_subTab then 
		return
	end
	self.m_subTab = tab
	for k=1, 8 do
		self.ui["m_btnSub" .. k]:setEnabled(k ~= tab)
	end
	self:sendCmdGetData(self.m_tab, self.m_subTab)
end

function S4ChampionRecordView:onBtnSub(pSender, event)
	local tag = pSender:getTag() - 1000
	self:setSubTabView(tag)
end

function S4ChampionRecordView:onClickDetail(pSender, event)
	local view = Drequire("game.dragonBattle.S8.DragonBattleS8RecordDetailView"):create(self.m_subTab)
	PopupViewController:addPopupView(view)
end

function S4ChampionRecordView:onClickSearch(pSender, event)
	CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
end

return S4ChampionRecordView
