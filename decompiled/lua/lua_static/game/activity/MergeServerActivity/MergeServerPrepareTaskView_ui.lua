----------------------------
-- Author: Elex
-- Date: 2019-09-27 Friday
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
local MergeServerPrepareTaskView_ui = class("MergeServerPrepareTaskView_ui")

--#ui propertys


--#function
function MergeServerPrepareTaskView_ui:create(owner, viewType, paramTable)
	local ret = MergeServerPrepareTaskView_ui.new()
	CustomUtility:LoadUi("MergeServerPrepareTaskView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function MergeServerPrepareTaskView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF18, "561001")
	LabelSmoker:setText(self.m_pLabelTTF20, "9700433")
end

function MergeServerPrepareTaskView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MergeServerPrepareTaskView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MergeServerPrepareTaskView_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function MergeServerPrepareTaskView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableViewTab", "game.WelfareIntegrate.kingRoad.integrateKingRoadTabCell", 0, 5, "integrateKingRoadTabCell")
end

function MergeServerPrepareTaskView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return MergeServerPrepareTaskView_ui

