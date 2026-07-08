----------------------------
-- Author: Elex
-- Date: 2019-05-14 Tuesday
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
local DragonBattleOBIntroView_ui = class("DragonBattleOBIntroView_ui")

--#ui propertys


--#function
function DragonBattleOBIntroView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleOBIntroView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleOBIntroView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleOBIntroView_ui:initLang()
end

function DragonBattleOBIntroView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleOBIntroView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonBattleOBIntroView_ui

