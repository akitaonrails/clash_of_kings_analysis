----------------------------
-- Author: Elex
-- Date: 2019-04-02 Tuesday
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
local TacticalDepTotalPreCell_ui = class("TacticalDepTotalPreCell_ui")

--#ui propertys


--#function
function TacticalDepTotalPreCell_ui:create(owner, viewType, paramTable)
	local ret = TacticalDepTotalPreCell_ui.new()
	CustomUtility:LoadUi("TacticalDepTotalPreCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TacticalDepTotalPreCell_ui:initLang()
end

function TacticalDepTotalPreCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TacticalDepTotalPreCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return TacticalDepTotalPreCell_ui

