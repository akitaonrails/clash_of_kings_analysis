----------------------------
-- Author: Elex
-- Date: 2019-05-10 Friday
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
local DragonBattlePlayOffRewardViewNew_ui = class("DragonBattlePlayOffRewardViewNew_ui")

--#ui propertys


--#function
function DragonBattlePlayOffRewardViewNew_ui:create(owner, viewType, paramTable)
	local ret = DragonBattlePlayOffRewardViewNew_ui.new()
	CustomUtility:LoadUi("DragonBattlePlayOffRewardViewNew.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattlePlayOffRewardViewNew_ui:initLang()
end

function DragonBattlePlayOffRewardViewNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattlePlayOffRewardViewNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattlePlayOffRewardViewNew_ui:onBtnWlRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnWlRewardClick", pSender, event)
end

function DragonBattlePlayOffRewardViewNew_ui:onBtnRankRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRankRewardClick", pSender, event)
end

return DragonBattlePlayOffRewardViewNew_ui

