----------------------------
-- Author: Elex
-- Date: 2021-06-25 Friday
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
local EpochInfoCell_ui = class("EpochInfoCell_ui")

--#ui propertys


--#function
function EpochInfoCell_ui:create(owner, viewType, paramTable)
	local ret = EpochInfoCell_ui.new()
	CustomUtility:LoadUi("EpochInfoCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function EpochInfoCell_ui:initLang()
end

function EpochInfoCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EpochInfoCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EpochInfoCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.Epoch.EpochProgressCell", 0, 3, "EpochProgressCell")
end

function EpochInfoCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return EpochInfoCell_ui

