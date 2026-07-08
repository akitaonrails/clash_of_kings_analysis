----------------------------
-- Author: Elex
-- Date: 2024-12-26 Thursday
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
local OLegendChapterView_ui = class("OLegendChapterView_ui")

--#ui propertys


--#function
function OLegendChapterView_ui:create(owner, viewType, paramTable)
	local ret = OLegendChapterView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OLegendChapterView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendChapterView_ui:initLang()
	LabelSmoker:setText(self.m_lbTip, "149254")
	LabelSmoker:setText(self.m_titleTxt, "52902695")
end

function OLegendChapterView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendChapterView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendChapterView_ui:onClickTaskGroupBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTaskGroupBtn", pSender, event)
end

function OLegendChapterView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function OLegendChapterView_ui:onClickFAQ(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFAQ", pSender, event)
end

function OLegendChapterView_ui:onClickGmGuide(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGmGuide", pSender, event)
end

return OLegendChapterView_ui

