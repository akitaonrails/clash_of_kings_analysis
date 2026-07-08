----------------------------
-- Author: Elex
-- Date: 2019-02-22 Friday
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
local VoidBattlefieldFunctionCell_ui = class("VoidBattlefieldFunctionCell_ui")

--#ui propertys


--#function
function VoidBattlefieldFunctionCell_ui:create(owner, viewType, paramTable)
	local ret = VoidBattlefieldFunctionCell_ui.new()
	CustomUtility:LoadUi("VoidBattlefieldFunctionCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function VoidBattlefieldFunctionCell_ui:initLang()
end

function VoidBattlefieldFunctionCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function VoidBattlefieldFunctionCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return VoidBattlefieldFunctionCell_ui

