----------------------------
-- Author: Elex
-- Date: 2024-04-22 Monday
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
local HeroBadgeAdvanceSelectView_ui = class("HeroBadgeAdvanceSelectView_ui")

--#ui propertys


--#function
function HeroBadgeAdvanceSelectView_ui:create(owner, viewType, paramTable)
	local ret = HeroBadgeAdvanceSelectView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("HeroBadgeAdvanceSelectView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroBadgeAdvanceSelectView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "52620224")
	ButtonSmoker:setText(self.m_btnSelect, "101731")
end

function HeroBadgeAdvanceSelectView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroBadgeAdvanceSelectView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroBadgeAdvanceSelectView_ui:onClickSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelect", pSender, event)
end

return HeroBadgeAdvanceSelectView_ui

