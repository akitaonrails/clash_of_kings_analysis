----------------------------
-- Author: Elex
-- Date: 2023-08-31 Thursday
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
local BeginnerJoinAllianceView_ui = class("BeginnerJoinAllianceView_ui")

--#ui propertys


--#function
function BeginnerJoinAllianceView_ui:create(owner, viewType, paramTable)
	local ret = BeginnerJoinAllianceView_ui.new()
	CustomUtility:LoadUi("BeginnerJoinAllianceView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function BeginnerJoinAllianceView_ui:initLang()
end

function BeginnerJoinAllianceView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BeginnerJoinAllianceView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BeginnerJoinAllianceView_ui:onSearchClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSearchClick", pSender, event)
end

function BeginnerJoinAllianceView_ui:createAlliacne(pSender, event)
	ButtonSmoker:forwardFunction(self, "createAlliacne", pSender, event)
end

function BeginnerJoinAllianceView_ui:initTableView()
	TableViewSmoker:createView(self, "m_list", "game.BeginnerStory.alliance.BeginnerJoinAllianceCell", 1, 5, "BeginnerJoinAlliaceCell")
end

function BeginnerJoinAllianceView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return BeginnerJoinAllianceView_ui

