----------------------------
-- Author: Elex
-- Date: 2024-11-04 Monday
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
local DragonBattleRewardView_ui = class("DragonBattleRewardView_ui")

--#ui propertys


--#function
function DragonBattleRewardView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleRewardView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleRewardView_New.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleRewardView_ui:initLang()
end

function DragonBattleRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleRewardView_ui:onBtnWlRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnWlRewardClick", pSender, event)
end

function DragonBattleRewardView_ui:onBtnRankRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRankRewardClick", pSender, event)
end

function DragonBattleRewardView_ui:onBtnRoundRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRoundRewardClick", pSender, event)
end

return DragonBattleRewardView_ui

