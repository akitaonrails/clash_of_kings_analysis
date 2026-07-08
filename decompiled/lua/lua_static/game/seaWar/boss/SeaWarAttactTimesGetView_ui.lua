----------------------------
-- Author: Elex
-- Date: 2022-03-02 Wednesday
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
local SeaWarAttactTimesGetView_ui = class("SeaWarAttactTimesGetView_ui")

--#ui propertys


--#function
function SeaWarAttactTimesGetView_ui:create(owner, viewType, paramTable)
	local ret = SeaWarAttactTimesGetView_ui.new()
	CustomUtility:LoadUi("SeaWarAttactTimesGetView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function SeaWarAttactTimesGetView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "164951")
	LabelSmoker:setText(self.m_lblRuleDes, "165120")
end

function SeaWarAttactTimesGetView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SeaWarAttactTimesGetView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SeaWarAttactTimesGetView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function SeaWarAttactTimesGetView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.seaWar.boss.SeaWarAttactTimesGetCell", 1, 5, "SeaWarAttactTimesGetCell")
end

function SeaWarAttactTimesGetView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SeaWarAttactTimesGetView_ui

