----------------------------
-- Author: Elex
-- Date: 2019-04-25 Thursday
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
local DragonBattleOBRallyCell_ui = class("DragonBattleOBRallyCell_ui")

--#ui propertys


--#function
function DragonBattleOBRallyCell_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleOBRallyCell_ui.new()
	CustomUtility:LoadUi("DragonBattleOBRallyCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleOBRallyCell_ui:initLang()
end

function DragonBattleOBRallyCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleOBRallyCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonBattleOBRallyCell_ui

