----------------------------
-- Author: Elex
-- Date: 2026-05-11 Monday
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
local integrateShadowSkillViewOld_ui = class("integrateShadowSkillViewOld_ui")

--#ui propertys


--#function
function integrateShadowSkillViewOld_ui:create(owner, viewType, paramTable)
	local ret = integrateShadowSkillViewOld_ui.new()
	CustomUtility:LoadUi("integrateShadowSkillViewOld.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function integrateShadowSkillViewOld_ui:initLang()
	LabelSmoker:setText(self.m_text1, "681264")
	ButtonSmoker:setText(self.m_pControlButton64, "confirm")
end

function integrateShadowSkillViewOld_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateShadowSkillViewOld_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateShadowSkillViewOld_ui:onClickConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfirm", pSender, event)
end

return integrateShadowSkillViewOld_ui

