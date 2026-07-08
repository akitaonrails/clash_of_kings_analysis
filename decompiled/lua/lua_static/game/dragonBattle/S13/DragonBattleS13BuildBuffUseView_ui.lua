----------------------------
-- Author: Elex
-- Date: 2025-10-15 Wednesday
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
local DragonBattleS13BuildBuffUseView_ui = class("DragonBattleS13BuildBuffUseView_ui")

--#ui propertys


--#function
function DragonBattleS13BuildBuffUseView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS13BuildBuffUseView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS13BuildBuffUseView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS13BuildBuffUseView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "53139815")
end

function DragonBattleS13BuildBuffUseView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS13BuildBuffUseView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS13BuildBuffUseView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function DragonBattleS13BuildBuffUseView_ui:onClickUse(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUse", pSender, event)
end

return DragonBattleS13BuildBuffUseView_ui

