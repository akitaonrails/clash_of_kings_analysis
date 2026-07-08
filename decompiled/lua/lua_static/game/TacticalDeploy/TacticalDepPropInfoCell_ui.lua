----------------------------
-- Author: Elex
-- Date: 2019-02-20 Wednesday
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
local TacticalDepPropInfoCell_ui = class("TacticalDepPropInfoCell_ui")

--#ui propertys


--#function
function TacticalDepPropInfoCell_ui:create(owner, viewType, paramTable)
	local ret = TacticalDepPropInfoCell_ui.new()
	CustomUtility:LoadUi("TacticalDepPropInfoCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TacticalDepPropInfoCell_ui:initLang()
end

function TacticalDepPropInfoCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TacticalDepPropInfoCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return TacticalDepPropInfoCell_ui

