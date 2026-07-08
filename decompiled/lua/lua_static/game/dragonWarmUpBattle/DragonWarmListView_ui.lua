----------------------------
-- Author: Elex
-- Date: 2019-05-24 Friday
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
local DragonWarmListView_ui = class("DragonWarmListView_ui")

--#ui propertys


--#function
function DragonWarmListView_ui:create(owner, viewType, paramTable)
	local ret = DragonWarmListView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonWarmListView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonWarmListView_ui:initLang()
end

function DragonWarmListView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonWarmListView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonWarmListView_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView25", "game.dragonWarmUpBattle.DragonWarmListCell", 1, 10, "DragonWarmListCell")
end

function DragonWarmListView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonWarmListView_ui

