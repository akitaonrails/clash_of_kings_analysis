----------------------------
-- Author: Elex
-- Date: 2019-12-04 Wednesday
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
local DarkCivGainCell_ui = class("DarkCivGainCell_ui")

--#ui propertys


--#function
function DarkCivGainCell_ui:create(owner, viewType, paramTable)
	local ret = DarkCivGainCell_ui.new()
	CustomUtility:LoadUi("DarkCivGainCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DarkCivGainCell_ui:initLang()
end

function DarkCivGainCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DarkCivGainCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DarkCivGainCell_ui

