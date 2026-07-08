----------------------------
-- Author: Elex
-- Date: 2023-11-21 Tuesday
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
local DragonBattleS11WarmUpNode_ui = class("DragonBattleS11WarmUpNode_ui")

--#ui propertys


--#function
function DragonBattleS11WarmUpNode_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS11WarmUpNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS11WarmUpNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS11WarmUpNode_ui:initLang()
	MarqueeSmoker:setText(self.m_lblExplain, "52525514")
	MarqueeSmoker:setText(self.m_lblSchedule, "52525514")
	MarqueeSmoker:setText(self.m_lblShowReward, "52525514")
end

function DragonBattleS11WarmUpNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS11WarmUpNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS11WarmUpNode_ui:onClickVideo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickVideo", pSender, event)
end

function DragonBattleS11WarmUpNode_ui:onClickBtnReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnReward", pSender, event)
end

function DragonBattleS11WarmUpNode_ui:onClickExplain(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExplain", pSender, event)
end

function DragonBattleS11WarmUpNode_ui:onClickSchedule(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSchedule", pSender, event)
end

function DragonBattleS11WarmUpNode_ui:onClickShowReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShowReward", pSender, event)
end

return DragonBattleS11WarmUpNode_ui

