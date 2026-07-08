----------------------------
-- Author: Elex
-- Date: 2022-03-22 Tuesday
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
local NA_BuffView_ui = class("NA_BuffView_ui")

--#ui propertys


--#function
function NA_BuffView_ui:create(owner, viewType, paramTable)
	local ret = NA_BuffView_ui.new()
	CustomUtility:LoadUi("NA_BuffView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function NA_BuffView_ui:initLang()
end

function NA_BuffView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NA_BuffView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NA_BuffView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.NightArena.NA_BuffCell", 1, 10, "NA_BuffCell")
end

function NA_BuffView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NA_BuffView_ui

