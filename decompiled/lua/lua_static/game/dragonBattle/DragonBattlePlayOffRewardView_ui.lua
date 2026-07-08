----------------------------
-- Author: Elex
-- Date: 2018-12-28 Friday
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
local DragonBattlePlayOffRewardView_ui = class("DragonBattlePlayOffRewardView_ui")

--#ui propertys


--#function
function DragonBattlePlayOffRewardView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattlePlayOffRewardView_ui.new()
	CustomUtility:LoadUi("DragonBattlePlayOffRewardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattlePlayOffRewardView_ui:initLang()
end

function DragonBattlePlayOffRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattlePlayOffRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonBattlePlayOffRewardView_ui

