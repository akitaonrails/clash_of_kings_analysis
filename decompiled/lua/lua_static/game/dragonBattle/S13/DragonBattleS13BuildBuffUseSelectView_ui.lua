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
local DragonBattleS13BuildBuffUseSelectView_ui = class("DragonBattleS13BuildBuffUseSelectView_ui")

--#ui propertys


--#function
function DragonBattleS13BuildBuffUseSelectView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS13BuildBuffUseSelectView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("DragonBattleS13BuildBuffUseSelectView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS13BuildBuffUseSelectView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "53139817")
end

function DragonBattleS13BuildBuffUseSelectView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS13BuildBuffUseSelectView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS13BuildBuffUseSelectView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function DragonBattleS13BuildBuffUseSelectView_ui:onClickUse(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUse", pSender, event)
end

return DragonBattleS13BuildBuffUseSelectView_ui

