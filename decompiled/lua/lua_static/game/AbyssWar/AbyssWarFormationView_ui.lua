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
local AbyssWarFormationView_ui = class("AbyssWarFormationView_ui")

--#ui propertys


--#function
function AbyssWarFormationView_ui:create(owner, viewType, paramTable)
	local ret = AbyssWarFormationView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("AbyssWarFormationView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AbyssWarFormationView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "105150")
	ButtonSmoker:setText(self.m_marchBtn, "52793132")
	ButtonSmoker:setText(self.m_quickBtn, "52793131")
end

function AbyssWarFormationView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AbyssWarFormationView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AbyssWarFormationView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function AbyssWarFormationView_ui:onControlButton2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton2", pSender, event)
end

function AbyssWarFormationView_ui:onClickMarchBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMarchBtn", pSender, event)
end

function AbyssWarFormationView_ui:onClickQuickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickQuickBtn", pSender, event)
end

return AbyssWarFormationView_ui

