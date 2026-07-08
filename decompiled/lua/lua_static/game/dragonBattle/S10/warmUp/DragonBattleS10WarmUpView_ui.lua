----------------------------
-- Author: Elex
-- Date: 2022-12-13 Tuesday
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
local DragonBattleS10WarmUpView_ui = class("DragonBattleS10WarmUpView_ui")

--#ui propertys


--#function
function DragonBattleS10WarmUpView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS10WarmUpView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS10WarmUpView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS10WarmUpView_ui:initLang()
end

function DragonBattleS10WarmUpView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS10WarmUpView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS10WarmUpView_ui:onClickBtnReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnReward", pSender, event)
end

function DragonBattleS10WarmUpView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function DragonBattleS10WarmUpView_ui:onClickVideo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickVideo", pSender, event)
end

function DragonBattleS10WarmUpView_ui:onClickExplain(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExplain", pSender, event)
end

function DragonBattleS10WarmUpView_ui:onClickSchedule(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSchedule", pSender, event)
end

function DragonBattleS10WarmUpView_ui:onClickShowReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShowReward", pSender, event)
end

return DragonBattleS10WarmUpView_ui

