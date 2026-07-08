----------------------------
-- Author: Elex
-- Date: 2025-10-16 Thursday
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
local HeroBadgeAdvanceView_ui = class("HeroBadgeAdvanceView_ui")

--#ui propertys


--#function
function HeroBadgeAdvanceView_ui:create(owner, viewType, paramTable)
	local ret = HeroBadgeAdvanceView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("HeroBadgeAdvanceView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroBadgeAdvanceView_ui:initLang()
	LabelSmoker:setText(self.m_lbSmallTitle1, "52620222")
	LabelSmoker:setText(self.m_lbSmallTitle2, "52620223")
	LabelSmoker:setText(self.m_lbBtn, "194007")
	LabelSmoker:setText(self.m_titleTxt, "52620221")
end

function HeroBadgeAdvanceView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroBadgeAdvanceView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroBadgeAdvanceView_ui:onClickSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelect", pSender, event)
end

function HeroBadgeAdvanceView_ui:onClickAdvance(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAdvance", pSender, event)
end

function HeroBadgeAdvanceView_ui:onClickGet1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet1", pSender, event)
end

function HeroBadgeAdvanceView_ui:onClickGet2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet2", pSender, event)
end

return HeroBadgeAdvanceView_ui

