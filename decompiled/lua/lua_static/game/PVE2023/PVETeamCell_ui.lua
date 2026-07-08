----------------------------
-- Author: Elex
-- Date: 2024-01-03 Wednesday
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
local PVETeamCell_ui = class("PVETeamCell_ui")

--#ui propertys


--#function
function PVETeamCell_ui:create(owner, viewType, paramTable)
	local ret = PVETeamCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PVETeamCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PVETeamCell_ui:initLang()
end

function PVETeamCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVETeamCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PVETeamCell_ui:onClickJoin(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickJoin", pSender, event)
end

function PVETeamCell_ui:onClickKick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickKick", pSender, event)
end

return PVETeamCell_ui

