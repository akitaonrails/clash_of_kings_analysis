----------------------------
-- Author: Elex
-- Date: 2025-12-15 Monday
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
local AbyssWarBattleFailure_ui = class("AbyssWarBattleFailure_ui")

--#ui propertys


--#function
function AbyssWarBattleFailure_ui:create(owner, viewType, paramTable)
	local ret = AbyssWarBattleFailure_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(777, true)
	CustomUtility:LoadUi("AbyssWarBattleFailure.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AbyssWarBattleFailure_ui:initLang()
	ButtonSmoker:setText(self.m_btnOkLose, "169780")
	ButtonSmoker:setText(self.m_btnAgain, "164842")
end

function AbyssWarBattleFailure_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AbyssWarBattleFailure_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AbyssWarBattleFailure_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

function AbyssWarBattleFailure_ui:onAgainBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAgainBtnClick", pSender, event)
end

return AbyssWarBattleFailure_ui

