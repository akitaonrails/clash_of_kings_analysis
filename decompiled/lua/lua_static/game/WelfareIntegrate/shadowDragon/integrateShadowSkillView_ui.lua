----------------------------
-- Author: Elex
-- Date: 2026-04-22 Wednesday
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
local integrateShadowSkillView_ui = class("integrateShadowSkillView_ui")

--#ui propertys


--#function
function integrateShadowSkillView_ui:create(owner, viewType, paramTable)
	local ret = integrateShadowSkillView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("integrateShadowSkillView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function integrateShadowSkillView_ui:initLang()
	LabelSmoker:setText(self.m_text1, "681264")
	ButtonSmoker:setText(self.m_pControlButton64, "confirm")
end

function integrateShadowSkillView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateShadowSkillView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateShadowSkillView_ui:onClickConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfirm", pSender, event)
end

function integrateShadowSkillView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return integrateShadowSkillView_ui

