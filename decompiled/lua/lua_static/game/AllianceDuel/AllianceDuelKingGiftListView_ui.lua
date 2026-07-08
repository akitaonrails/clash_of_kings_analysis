----------------------------
-- Author: Elex
-- Date: 2019-12-19 Thursday
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local AllianceDuelKingGiftListView_ui = class("AllianceDuelKingGiftListView_ui")

--#ui propertys


--#function
function AllianceDuelKingGiftListView_ui:create(owner, viewType, paramTable)
	local ret = AllianceDuelKingGiftListView_ui.new()
	CustomUtility:LoadUi("AllianceDuelKingGiftListView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AllianceDuelKingGiftListView_ui:initLang()
	LabelSmoker:setText(self.m_lblWinTimes, "624028")
	LabelSmoker:setText(self.m_lblLeftTimes, "624029")
	LabelSmoker:setText(self.m_titleTxt, "623909")
	LabelSmoker:setText(self.m_lblDes, "624039")
end

function AllianceDuelKingGiftListView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceDuelKingGiftListView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceDuelKingGiftListView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function AllianceDuelKingGiftListView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function AllianceDuelKingGiftListView_ui:bottomBlockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "bottomBlockClick", pSender, event)
end

function AllianceDuelKingGiftListView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.AllianceDuel.AllianceDuelKingGiftListCell", 1, 5, "AllianceDuelKingGiftListCell")
end

function AllianceDuelKingGiftListView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AllianceDuelKingGiftListView_ui

