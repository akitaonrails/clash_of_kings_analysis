----------------------------
-- Author: Elex
-- Date: 2026-01-21 Wednesday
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
local AbyssWarBattleSuccess_ui = class("AbyssWarBattleSuccess_ui")

--#ui propertys


--#function
function AbyssWarBattleSuccess_ui:create(owner, viewType, paramTable)
	local ret = AbyssWarBattleSuccess_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(777, true)
	CustomUtility:LoadUi("AbyssWarBattleSuccess.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AbyssWarBattleSuccess_ui:initLang()
	LabelSmoker:setText(self.m_pLabelReward, "52793120")
	ButtonSmoker:setText(self.m_btnReturn, "52793121")
	ButtonSmoker:setText(self.m_btnContinue, "52793122")
end

function AbyssWarBattleSuccess_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AbyssWarBattleSuccess_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AbyssWarBattleSuccess_ui:onAuto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAuto", pSender, event)
end

function AbyssWarBattleSuccess_ui:onClickReturn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReturn", pSender, event)
end

function AbyssWarBattleSuccess_ui:onClickContinue(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickContinue", pSender, event)
end

return AbyssWarBattleSuccess_ui

