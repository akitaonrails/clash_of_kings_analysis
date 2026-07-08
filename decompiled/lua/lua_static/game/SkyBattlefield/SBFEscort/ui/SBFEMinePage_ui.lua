----------------------------
-- Author: Elex
-- Date: 2024-06-25 Tuesday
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
local SBFEMinePage_ui = class("SBFEMinePage_ui")

--#ui propertys


--#function
function SBFEMinePage_ui:create(owner, viewType, paramTable)
	local ret = SBFEMinePage_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SBFEMinePage.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFEMinePage_ui:initLang()
	LabelSmoker:setText(self.m_titleText, "41576005")
	LabelSmoker:setText(self.m_text1, "52661353")
	LabelSmoker:setText(self.m_text5, "41576015")
	LabelSmoker:setText(self.m_pLabelTTF90, "41576114")
	LabelSmoker:setText(self.m_bookName, "41576114")
end

function SBFEMinePage_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFEMinePage_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFEMinePage_ui:onClickInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfo", pSender, event)
end

function SBFEMinePage_ui:onClickInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfo", pSender, event)
end

function SBFEMinePage_ui:onClickStore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickStore", pSender, event)
end

function SBFEMinePage_ui:onClickBook(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBook", pSender, event)
end

return SBFEMinePage_ui

