----------------------------
-- Author: Elex
-- Date: 2019-02-16 Saturday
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
local TacticalDepBattlePropCell_ui = class("TacticalDepBattlePropCell_ui")

--#ui propertys


--#function
function TacticalDepBattlePropCell_ui:create(owner, viewType, paramTable)
	local ret = TacticalDepBattlePropCell_ui.new()
	CustomUtility:LoadUi("TacticalDepBattlePropCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TacticalDepBattlePropCell_ui:initLang()
end

function TacticalDepBattlePropCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TacticalDepBattlePropCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TacticalDepBattlePropCell_ui:onClickInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfo", pSender, event)
end

return TacticalDepBattlePropCell_ui

