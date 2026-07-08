----------------------------
-- Author: Elex
-- Date: 2024-02-26 Monday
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
local PVETouchTipsView_ui = class("PVETouchTipsView_ui")

--#ui propertys


--#function
function PVETouchTipsView_ui:create(owner, viewType, paramTable)
	local ret = PVETouchTipsView_ui.new()
	CustomUtility:LoadUi("PVETouchTipsView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function PVETouchTipsView_ui:initLang()
	LabelSmoker:setText(self.m_lblContent, "140361")
end

function PVETouchTipsView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVETouchTipsView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PVETouchTipsView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.PVE2023.PVERole.PVETouchTipsCell", 1, 5, "PVETouchTipsCell")
end

function PVETouchTipsView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return PVETouchTipsView_ui

