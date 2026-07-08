----------------------------
-- Author: Elex
-- Date: 2021-05-11 Tuesday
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
local HeroBadgeBreakAll_ui = class("HeroBadgeBreakAll_ui")

--#ui propertys


--#function
function HeroBadgeBreakAll_ui:create(owner, viewType, paramTable)
	local ret = HeroBadgeBreakAll_ui.new()
	CustomUtility:LoadUi("HeroBadgeBreakAll.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroBadgeBreakAll_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9711882")
	LabelSmoker:setText(self.m_lblContent, "671751")
	ButtonSmoker:setText(self.m_btnClear, "9711882")
end

function HeroBadgeBreakAll_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroBadgeBreakAll_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroBadgeBreakAll_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function HeroBadgeBreakAll_ui:onClickBreak(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBreak", pSender, event)
end

return HeroBadgeBreakAll_ui

