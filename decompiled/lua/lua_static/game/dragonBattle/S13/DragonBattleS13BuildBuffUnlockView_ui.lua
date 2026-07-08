----------------------------
-- Author: Elex
-- Date: 2025-09-01 Monday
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
local DragonBattleS13BuildBuffUnlockView_ui = class("DragonBattleS13BuildBuffUnlockView_ui")

--#ui propertys


--#function
function DragonBattleS13BuildBuffUnlockView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS13BuildBuffUnlockView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS13BuildBuffUnlockView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS13BuildBuffUnlockView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "53139814")
end

function DragonBattleS13BuildBuffUnlockView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS13BuildBuffUnlockView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS13BuildBuffUnlockView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function DragonBattleS13BuildBuffUnlockView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

return DragonBattleS13BuildBuffUnlockView_ui

