----------------------------
-- Author: Elex
-- Date: 2019-06-06 Thursday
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
local DragonBattleObMvpCmpCell_ui = class("DragonBattleObMvpCmpCell_ui")

--#ui propertys


--#function
function DragonBattleObMvpCmpCell_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleObMvpCmpCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleObMvpCmpCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleObMvpCmpCell_ui:initLang()
end

function DragonBattleObMvpCmpCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleObMvpCmpCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonBattleObMvpCmpCell_ui

