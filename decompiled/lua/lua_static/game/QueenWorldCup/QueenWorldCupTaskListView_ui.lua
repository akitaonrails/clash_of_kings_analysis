----------------------------
-- Author: Elex
-- Date: 2019-10-23 Wednesday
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
local QueenWorldCupTaskListView_ui = class("QueenWorldCupTaskListView_ui")

--#ui propertys


--#function
function QueenWorldCupTaskListView_ui:create(owner, viewType, paramTable)
	local ret = QueenWorldCupTaskListView_ui.new()
	CustomUtility:LoadUi("QueenWorldCupTaskListView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function QueenWorldCupTaskListView_ui:initLang()
	LabelSmoker:setText(self.m_lbl1, "623557")
	LabelSmoker:setText(self.m_lbl2, "623558")
	ButtonSmoker:setText(self.m_btnGotoSignUp, "623408")
end

function QueenWorldCupTaskListView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QueenWorldCupTaskListView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QueenWorldCupTaskListView_ui:onClickBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuy", pSender, event)
end

function QueenWorldCupTaskListView_ui:bottomBlockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "bottomBlockClick", pSender, event)
end

function QueenWorldCupTaskListView_ui:onClickGotoSignUp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGotoSignUp", pSender, event)
end

function QueenWorldCupTaskListView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.QueenWorldCup.QueenWorldCupTaskListCell", 1, 4, "QueenWorldCupTaskListCell")
end

function QueenWorldCupTaskListView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return QueenWorldCupTaskListView_ui

