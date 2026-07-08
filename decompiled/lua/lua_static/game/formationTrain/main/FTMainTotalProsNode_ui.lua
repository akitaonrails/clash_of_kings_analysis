----------------------------
-- Author: Elex
-- Date: 2020-03-03 Tuesday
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
local FTMainTotalProsNode_ui = class("FTMainTotalProsNode_ui")

--#ui propertys


--#function
function FTMainTotalProsNode_ui:create(owner, viewType, paramTable)
	local ret = FTMainTotalProsNode_ui.new()
	CustomUtility:LoadUi("FTMainTotalProsNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FTMainTotalProsNode_ui:initLang()
	LabelSmoker:setText(self.m_lblTotal, "9711831")
	LabelSmoker:setText(self.m_lblSuit, "9711832")
end

function FTMainTotalProsNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTMainTotalProsNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTMainTotalProsNode_ui:onClickTotal(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTotal", pSender, event)
end

function FTMainTotalProsNode_ui:onClickSuit(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSuit", pSender, event)
end

function FTMainTotalProsNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView1", "game.formationTrain.main.FTMainTotalProsTCell", 1, 5, "FTMainTotalProsTcell")
	TableViewSmoker:createView(self, "m_pTableView2", "game.formationTrain.main.FTMainTotalProsSCell", 1, 3, "FTMainTotalProsScell")
end

function FTMainTotalProsNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FTMainTotalProsNode_ui

