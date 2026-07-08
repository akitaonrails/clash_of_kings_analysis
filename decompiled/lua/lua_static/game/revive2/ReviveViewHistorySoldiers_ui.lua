----------------------------
-- Author: Elex
-- Date: 2019-04-16 Tuesday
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
local ReviveViewHistorySoldiers_ui = class("ReviveViewHistorySoldiers_ui")

--#ui propertys


--#function
function ReviveViewHistorySoldiers_ui:create(owner, viewType, paramTable)
	local ret = ReviveViewHistorySoldiers_ui.new()
	CustomUtility:LoadUi("ReviveViewHistorySoldiers.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ReviveViewHistorySoldiers_ui:initLang()
	LabelSmoker:setText(self.m_labelEmpty, "562000")
	LabelSmoker:setText(self.m_pLabelTTF16Time, "150961")
	LabelSmoker:setText(self.m_pLabelTTF16LaZhu, "153053")
	LabelSmoker:setText(self.m_pLabelTTF16ZhaoHui, "145024")
end

function ReviveViewHistorySoldiers_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ReviveViewHistorySoldiers_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ReviveViewHistorySoldiers_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.revive2.ReviveViewHistorySoldiersCell", 1, 9, "ReviveViewHistorySoldiersCell")
end

function ReviveViewHistorySoldiers_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ReviveViewHistorySoldiers_ui

