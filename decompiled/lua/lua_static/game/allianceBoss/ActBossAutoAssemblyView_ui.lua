----------------------------
-- Author: Elex
-- Date: 2026-05-18 Monday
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
local ActBossAutoAssemblyView_ui = class("ActBossAutoAssemblyView_ui")

--#ui propertys


--#function
function ActBossAutoAssemblyView_ui:create(owner, viewType, paramTable)
	local ret = ActBossAutoAssemblyView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("ActBossAutoAssemblyView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActBossAutoAssemblyView_ui:initLang()
	LabelSmoker:setText(self.m_armTitle, "182107")
	LabelSmoker:setText(self.m_allJoinText, "182107")
	LabelSmoker:setText(self.m_useFormationText, "182107")
	LabelSmoker:setText(self.m_joinTitle, "182107")
	LabelSmoker:setText(self.m_autoJoinText, "182107")
	LabelSmoker:setText(self.m_fightTitle, "182107")
	LabelSmoker:setText(self.m_infoText, "182107")
end

function ActBossAutoAssemblyView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActBossAutoAssemblyView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActBossAutoAssemblyView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function ActBossAutoAssemblyView_ui:onClickChoose1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChoose1", pSender, event)
end

function ActBossAutoAssemblyView_ui:onClickChoose2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChoose2", pSender, event)
end

function ActBossAutoAssemblyView_ui:onClickSetting(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSetting", pSender, event)
end

function ActBossAutoAssemblyView_ui:onClickJoinTps(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickJoinTps", pSender, event)
end

function ActBossAutoAssemblyView_ui:onClickChoose3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChoose3", pSender, event)
end

function ActBossAutoAssemblyView_ui:onClickTypeTips(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTypeTips", pSender, event)
end

function ActBossAutoAssemblyView_ui:onClickChoose4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChoose4", pSender, event)
end

function ActBossAutoAssemblyView_ui:onClickChoose5(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChoose5", pSender, event)
end

function ActBossAutoAssemblyView_ui:onClickStop(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickStop", pSender, event)
end

function ActBossAutoAssemblyView_ui:onClickStar(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickStar", pSender, event)
end

return ActBossAutoAssemblyView_ui

