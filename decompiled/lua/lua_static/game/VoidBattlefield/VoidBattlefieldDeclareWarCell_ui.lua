----------------------------
-- Author: Elex
-- Date: 2019-02-26 Tuesday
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
local VoidBattlefieldDeclareWarCell_ui = class("VoidBattlefieldDeclareWarCell_ui")

--#ui propertys


--#function
function VoidBattlefieldDeclareWarCell_ui:create(owner, viewType, paramTable)
	local ret = VoidBattlefieldDeclareWarCell_ui.new()
	CustomUtility:DoRes(10, true)
	CustomUtility:LoadUi("VoidBattlefieldDeclareWarCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function VoidBattlefieldDeclareWarCell_ui:initLang()
end

function VoidBattlefieldDeclareWarCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function VoidBattlefieldDeclareWarCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return VoidBattlefieldDeclareWarCell_ui

