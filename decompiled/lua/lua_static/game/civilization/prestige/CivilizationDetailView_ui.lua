----------------------------
-- Author: Elex
-- Date: 2017-08-09 Wednesday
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
local CivilizationDetailView_ui = class("CivilizationDetailView_ui")

--#ui propertys


--#function
function CivilizationDetailView_ui:create(owner, viewType)
	local ret = CivilizationDetailView_ui.new()
	CustomUtility:LoadUi("CivilizationDetailView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then		owner:initTableViewByOwner()
	else		ret:initTableView()	end	return ret
end

function CivilizationDetailView_ui:initLang()
end

function CivilizationDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivilizationDetailView_ui:onHelpButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpButtonClick", pSender, event)
end

function CivilizationDetailView_ui:onDetailButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDetailButtonClick", pSender, event)
end

function CivilizationDetailView_ui:onRuleButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRuleButtonClick", pSender, event)
end

function CivilizationDetailView_ui:onEarningsButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onEarningsButtonClick", pSender, event)
end

function CivilizationDetailView_ui:initTableView()
	TableViewSmoker:createView(self, "m_detailListTableView", "game.civilization.prestige.CivilizationDetailCell", 1, 6, "CivilizationDetailCell")
	TableViewSmoker:createView(self, "m_ruleListTableView", "game.civilization.prestige.CivilizationDetailRuleCell", 1, 5, "CivilizationDetailRuleCell")
	TableViewSmoker:createView(self, "m_earListTableView", "game.civilization.prestige.CivilizationDetailEarningsCell", 1, 10, "CivilizationDetailEarningsCell")
end

function CivilizationDetailView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CivilizationDetailView_ui

