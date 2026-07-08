----------------------------
-- Author: Elex
-- Date: 2020-12-09 Wednesday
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
local FTNewFilterView_ui = class("FTNewFilterView_ui")

--#ui propertys


--#function
function FTNewFilterView_ui:create(owner, viewType, paramTable)
	local ret = FTNewFilterView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FTNewFilterView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTNewFilterView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "101528")
	LabelSmoker:setText(self.m_lblTitleQuality, "9711872")
	LabelSmoker:setText(self.m_lblQuality4, "111737")
	LabelSmoker:setText(self.m_lblQuality3, "111736")
	LabelSmoker:setText(self.m_lblQuality2, "111735")
	LabelSmoker:setText(self.m_lblQuality1, "111734")
	LabelSmoker:setText(self.m_lblTitleWear, "9711891")
	LabelSmoker:setText(self.m_lblWear4, "9711895")
	LabelSmoker:setText(self.m_lblWear3, "9711894")
	LabelSmoker:setText(self.m_lblWear2, "9711893")
	LabelSmoker:setText(self.m_lblWear1, "9711892")
	LabelSmoker:setText(self.m_lblTitleSuit, "9711873")
	LabelSmoker:setText(self.m_lblTitleExtGroup, "9711875")
	ButtonSmoker:setText(self.m_btnOK, "confirm")
	ButtonSmoker:setText(self.m_btnClear, "132247")
	MarqueeSmoker:setText(self.m_lblSuit4, "9712279")
	MarqueeSmoker:setText(self.m_lblSuit3, "9712278")
	MarqueeSmoker:setText(self.m_lblSuit2, "9712277")
	MarqueeSmoker:setText(self.m_lblSuit1, "9712276")
	MarqueeSmoker:setText(self.m_lblExtGroup4, "9712279")
	MarqueeSmoker:setText(self.m_lblExtGroup3, "9712278")
	MarqueeSmoker:setText(self.m_lblExtGroup2, "9712277")
	MarqueeSmoker:setText(self.m_lblExtGroup1, "9712276")
end

function FTNewFilterView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTNewFilterView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTNewFilterView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function FTNewFilterView_ui:onClickOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOK", pSender, event)
end

function FTNewFilterView_ui:onClickClear(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClear", pSender, event)
end

function FTNewFilterView_ui:onClickQuality(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickQuality", pSender, event)
end

function FTNewFilterView_ui:onClickQuality(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickQuality", pSender, event)
end

function FTNewFilterView_ui:onClickQuality(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickQuality", pSender, event)
end

function FTNewFilterView_ui:onClickQuality(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickQuality", pSender, event)
end

function FTNewFilterView_ui:onClickWear(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickWear", pSender, event)
end

function FTNewFilterView_ui:onClickWear(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickWear", pSender, event)
end

function FTNewFilterView_ui:onClickWear(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickWear", pSender, event)
end

function FTNewFilterView_ui:onClickWear(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickWear", pSender, event)
end

function FTNewFilterView_ui:onClickSuit(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSuit", pSender, event)
end

function FTNewFilterView_ui:onClickSuit(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSuit", pSender, event)
end

function FTNewFilterView_ui:onClickSuit(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSuit", pSender, event)
end

function FTNewFilterView_ui:onClickSuit(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSuit", pSender, event)
end

function FTNewFilterView_ui:onClickExtGroup(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExtGroup", pSender, event)
end

function FTNewFilterView_ui:onClickExtGroup(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExtGroup", pSender, event)
end

function FTNewFilterView_ui:onClickExtGroup(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExtGroup", pSender, event)
end

function FTNewFilterView_ui:onClickExtGroup(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExtGroup", pSender, event)
end

return FTNewFilterView_ui

