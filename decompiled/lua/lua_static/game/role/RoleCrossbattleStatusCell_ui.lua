----------------------------
-- Author: Elex
-- Date: 2018-08-24 Friday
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
local RoleCrossbattleStatusCell_ui = class("RoleCrossbattleStatusCell_ui")

--#ui propertys


--#function
function RoleCrossbattleStatusCell_ui:create(owner, viewType, paramTable)
	local ret = RoleCrossbattleStatusCell_ui.new()
	CustomUtility:LoadUi("RoleCrossbattleStatusCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RoleCrossbattleStatusCell_ui:initLang()
end

function RoleCrossbattleStatusCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RoleCrossbattleStatusCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return RoleCrossbattleStatusCell_ui

