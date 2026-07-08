----------------------------
-- Author: Elex
-- Date: 2020-12-01 Tuesday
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
local FTNewLuckDrawPool_ui = class("FTNewLuckDrawPool_ui")

--#ui propertys


--#function
function FTNewLuckDrawPool_ui:create(owner, viewType, paramTable)
	local ret = FTNewLuckDrawPool_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FTNewLuckDrawPool.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTNewLuckDrawPool_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "169941")
	LabelSmoker:setText(self.m_lblTabGroup8, "137061")
	LabelSmoker:setText(self.m_lblTabGroup7, "137060")
	LabelSmoker:setText(self.m_lblTabGroup6, "137059")
	LabelSmoker:setText(self.m_lblTabGroup5, "137058")
	LabelSmoker:setText(self.m_lblTabGroup4, "137057")
	LabelSmoker:setText(self.m_lblTabGroup3, "137056")
	LabelSmoker:setText(self.m_lblTabGroup2, "137055")
	LabelSmoker:setText(self.m_lblTabGroup1, "137054")
	LabelSmoker:setText(self.m_lblQuality4, "111737")
	LabelSmoker:setText(self.m_lblQuality3, "111736")
	LabelSmoker:setText(self.m_lblQuality2, "111735")
	LabelSmoker:setText(self.m_lblQuality1, "111734")
end

function FTNewLuckDrawPool_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTNewLuckDrawPool_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTNewLuckDrawPool_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function FTNewLuckDrawPool_ui:onClickGroup(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGroup", pSender, event)
end

function FTNewLuckDrawPool_ui:onClickGroup(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGroup", pSender, event)
end

function FTNewLuckDrawPool_ui:onClickGroup(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGroup", pSender, event)
end

function FTNewLuckDrawPool_ui:onClickGroup(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGroup", pSender, event)
end

function FTNewLuckDrawPool_ui:onClickTabGroup(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTabGroup", pSender, event)
end

function FTNewLuckDrawPool_ui:onClickTabGroup(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTabGroup", pSender, event)
end

function FTNewLuckDrawPool_ui:onClickTabGroup(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTabGroup", pSender, event)
end

function FTNewLuckDrawPool_ui:onClickTabGroup(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTabGroup", pSender, event)
end

function FTNewLuckDrawPool_ui:onClickTabGroup(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTabGroup", pSender, event)
end

function FTNewLuckDrawPool_ui:onClickTabGroup(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTabGroup", pSender, event)
end

function FTNewLuckDrawPool_ui:onClickTabGroup(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTabGroup", pSender, event)
end

function FTNewLuckDrawPool_ui:onClickTabGroup(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTabGroup", pSender, event)
end

function FTNewLuckDrawPool_ui:onClickQuality(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickQuality", pSender, event)
end

function FTNewLuckDrawPool_ui:onClickQuality(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickQuality", pSender, event)
end

function FTNewLuckDrawPool_ui:onClickQuality(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickQuality", pSender, event)
end

function FTNewLuckDrawPool_ui:onClickQuality(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickQuality", pSender, event)
end

return FTNewLuckDrawPool_ui

