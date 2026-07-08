----------------------------
-- Author: Elex
-- Date: 2019-03-05 Tuesday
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
local integrateKingRoadView_ui = class("integrateKingRoadView_ui")

--#ui propertys


--#function
function integrateKingRoadView_ui:create(owner, viewType, paramTable)
	local ret = integrateKingRoadView_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("integrateKingRoadView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function integrateKingRoadView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF18, "9700366")
	LabelSmoker:setText(self.m_pLabelTTF20, "9700433")
	LabelSmoker:setText(self.m_pLabelTTF21, "9700434")
end

function integrateKingRoadView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateKingRoadView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateKingRoadView_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function integrateKingRoadView_ui:onClickBtnBox(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBox", pSender, event)
end

function integrateKingRoadView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableViewTab", "game.WelfareIntegrate.kingRoad.integrateKingRoadTabCell", 0, 5, "integrateKingRoadTabCell")
end

function integrateKingRoadView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return integrateKingRoadView_ui

