----------------------------
-- Author: Elex
-- Date: 2026-02-02 Monday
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
local NewAllianceBossAttributeView_ui = class("NewAllianceBossAttributeView_ui")

--#ui propertys


--#function
function NewAllianceBossAttributeView_ui:create(owner, viewType, paramTable)
	local ret = NewAllianceBossAttributeView_ui.new()
	CustomUtility:LoadUi("NewAllianceBossAttributeView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewAllianceBossAttributeView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9461627")
	LabelSmoker:setText(self.m_valueLab, "560009")
	LabelSmoker:setText(self.m_levelLab, "500113")
end

function NewAllianceBossAttributeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewAllianceBossAttributeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewAllianceBossAttributeView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

return NewAllianceBossAttributeView_ui

