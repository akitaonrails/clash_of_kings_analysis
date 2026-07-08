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
local AbyssWarBattleReport_ui = class("AbyssWarBattleReport_ui")

--#ui propertys


--#function
function AbyssWarBattleReport_ui:create(owner, viewType, paramTable)
	local ret = AbyssWarBattleReport_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("AbyssWarBattleReport.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AbyssWarBattleReport_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "105150")
	LabelSmoker:setText(self.m_pLabelNoData, "138130")
end

function AbyssWarBattleReport_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AbyssWarBattleReport_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AbyssWarBattleReport_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function AbyssWarBattleReport_ui:onControlButton2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton2", pSender, event)
end

return AbyssWarBattleReport_ui

