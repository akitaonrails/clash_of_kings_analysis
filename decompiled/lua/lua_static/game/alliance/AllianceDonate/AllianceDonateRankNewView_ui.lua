----------------------------
-- Author: Elex
-- Date: 2020-03-17 Tuesday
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
local AllianceDonateRankNewView_ui = class("AllianceDonateRankNewView_ui")

--#ui propertys


--#function
function AllianceDonateRankNewView_ui:create(owner, viewType, paramTable)
	local ret = AllianceDonateRankNewView_ui.new()
	CustomUtility:LoadUi("AllianceDonateRankNewView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AllianceDonateRankNewView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "115823")
	LabelSmoker:setText(self.m_lblTab1Rank, "173331")
	LabelSmoker:setText(self.m_lblTab1Name, "173332")
	LabelSmoker:setText(self.m_lblTab1Active, "42500236")
	LabelSmoker:setText(self.m_lblLeft, "115812")
	LabelSmoker:setText(self.m_lblOrganize, "115300")
	LabelSmoker:setText(self.m_lblRight, "115813")
	LabelSmoker:setText(self.m_lblTab2Rank, "173331")
	LabelSmoker:setText(self.m_lblTab2Name, "173332")
	LabelSmoker:setText(self.m_lblTab2Con, "115811")
	LabelSmoker:setText(self.m_lblTab2Honour, "115810")
	ButtonSmoker:setText(self.m_btnMainTab1, "624553")
	ButtonSmoker:setText(self.m_btnMainTab2, "624554")
end

function AllianceDonateRankNewView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceDonateRankNewView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceDonateRankNewView_ui:onClickMainTab1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMainTab1", pSender, event)
end

function AllianceDonateRankNewView_ui:onClickMainTab2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMainTab2", pSender, event)
end

function AllianceDonateRankNewView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function AllianceDonateRankNewView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function AllianceDonateRankNewView_ui:onBtnLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnLeft", pSender, event)
end

function AllianceDonateRankNewView_ui:onBtnCenter(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnCenter", pSender, event)
end

function AllianceDonateRankNewView_ui:onBtnRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRight", pSender, event)
end

function AllianceDonateRankNewView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView1", "game.alliance.AllianceDonate.AllianceDonateRankNewCell", 1, 8, "AllianceDonateRankNewCell")
	TableViewSmoker:createView(self, "m_tableView2", "game.alliance.AllianceDonate.AllianceDonateRankNewCell", 1, 8, "AllianceDonateRankNewCell")
end

function AllianceDonateRankNewView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AllianceDonateRankNewView_ui

