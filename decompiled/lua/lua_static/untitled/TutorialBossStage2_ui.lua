----------------------------
-- Author: Elex
-- Date: 2023-06-25 Sunday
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
local TutorialBossStage2_ui = class("TutorialBossStage2_ui")

--#ui propertys


--#function
function TutorialBossStage2_ui:create(owner, viewType, paramTable)
	local ret = TutorialBossStage2_ui.new()
	CustomUtility:LoadUi("TutorialBossStage2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TutorialBossStage2_ui:initLang()
	LabelSmoker:setText(self.m_lb1, "52527230")
	LabelSmoker:setText(self.m_lb3, "4200146")
	LabelSmoker:setText(self.m_lb4, "115020")
end

function TutorialBossStage2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TutorialBossStage2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TutorialBossStage2_ui:onClickBox(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBox", pSender, event)
end

function TutorialBossStage2_ui:onClickMarch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMarch", pSender, event)
end

function TutorialBossStage2_ui:onClickJoin(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickJoin", pSender, event)
end

return TutorialBossStage2_ui

