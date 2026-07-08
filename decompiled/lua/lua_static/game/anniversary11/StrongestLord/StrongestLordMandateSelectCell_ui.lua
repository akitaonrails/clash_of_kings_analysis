----------------------------
-- Author: Elex
-- Date: 2025-07-25 Friday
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
local StrongestLordMandateSelectCell_ui = class("StrongestLordMandateSelectCell_ui")

--#ui propertys


--#function
function StrongestLordMandateSelectCell_ui:create(owner, viewType, paramTable)
	local ret = StrongestLordMandateSelectCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("StrongestLordMandateSelectCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function StrongestLordMandateSelectCell_ui:initLang()
end

function StrongestLordMandateSelectCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StrongestLordMandateSelectCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function StrongestLordMandateSelectCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.anniversary11.StrongestLord.StrongestLordMandateSelectEffectCell", 1, 10, "StrongestLordMandateSelectEffectCell")
end

function StrongestLordMandateSelectCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return StrongestLordMandateSelectCell_ui

