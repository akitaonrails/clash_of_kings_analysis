----------------------------
-- Author: Elex
-- Date: 2023-05-22 Monday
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
local CalendarActivityDetailView_ui = class("CalendarActivityDetailView_ui")

--#ui propertys


--#function
function CalendarActivityDetailView_ui:create(owner, viewType, paramTable)
	local ret = CalendarActivityDetailView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(100, true)
	CustomUtility:LoadUi("GuideGrowMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CalendarActivityDetailView_ui:initLang()
	LabelSmoker:setText(self.m_lbTitle, "52381226")
	LabelSmoker:setText(self.m_lb1, "105690")
	LabelSmoker:setText(self.m_lb2, "682049")
end

function CalendarActivityDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CalendarActivityDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CalendarActivityDetailView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function CalendarActivityDetailView_ui:onClickCloseTalk(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCloseTalk", pSender, event)
end

function CalendarActivityDetailView_ui:onClickHideBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHideBtn", pSender, event)
end

return CalendarActivityDetailView_ui

