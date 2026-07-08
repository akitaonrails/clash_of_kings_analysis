----------------------------
-- Author: Elex
-- Date: 2025-01-07 Tuesday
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
local OLegendChapterTaskView_ui = class("OLegendChapterTaskView_ui")

--#ui propertys


--#function
function OLegendChapterTaskView_ui:create(owner, viewType, paramTable)
	local ret = OLegendChapterTaskView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OLegendChapterTaskView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendChapterTaskView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "52902694")
end

function OLegendChapterTaskView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendChapterTaskView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendChapterTaskView_ui:onClickChapterBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChapterBtn", pSender, event)
end

function OLegendChapterTaskView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function OLegendChapterTaskView_ui:onClickFAQ(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFAQ", pSender, event)
end

function OLegendChapterTaskView_ui:onClickGmGuide(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGmGuide", pSender, event)
end

return OLegendChapterTaskView_ui

