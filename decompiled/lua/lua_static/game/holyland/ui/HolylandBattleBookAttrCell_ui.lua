----------------------------
-- Author: Elex
-- Date: 2025-05-14 Wednesday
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
local HolylandBattleBookAttrCell_ui = class("HolylandBattleBookAttrCell_ui")

--#ui propertys


--#function
function HolylandBattleBookAttrCell_ui:create(owner, viewType, paramTable)
	local ret = HolylandBattleBookAttrCell_ui.new()
	CustomUtility:LoadUi("HolylandBookAttrCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolylandBattleBookAttrCell_ui:initLang()
end

function HolylandBattleBookAttrCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolylandBattleBookAttrCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HolylandBattleBookAttrCell_ui

