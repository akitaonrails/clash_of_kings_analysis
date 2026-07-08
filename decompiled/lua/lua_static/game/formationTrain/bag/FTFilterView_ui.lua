----------------------------
-- Author: Elex
-- Date: 2020-06-10 Wednesday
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
local FTFilterView_ui = class("FTFilterView_ui")

--#ui propertys


--#function
function FTFilterView_ui:create(owner, viewType, paramTable)
	local ret = FTFilterView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FTFilterView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTFilterView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "101528")
	LabelSmoker:setText(self.m_lblTitleQuality, "9711872")
	LabelSmoker:setText(self.m_titleQualityMore, "9711598")
	LabelSmoker:setText(self.m_lblTitleWearLock, "9711891")
	LabelSmoker:setText(self.m_titleWearLockMore, "9711598")
	LabelSmoker:setText(self.m_lblTitleSuit, "9711873")
	LabelSmoker:setText(self.m_lblTitlePosition, "9711889")
	LabelSmoker:setText(self.m_lblTitleMore, "9711874")
	LabelSmoker:setText(self.m_lblTitleMoreBtn, "9711598")
	LabelSmoker:setText(self.m_lblTitleExtGroup, "9711875")
	ButtonSmoker:setText(self.m_btnOK, "confirm")
	ButtonSmoker:setText(self.m_btnClear, "132247")
end

function FTFilterView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTFilterView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTFilterView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function FTFilterView_ui:onClickOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOK", pSender, event)
end

function FTFilterView_ui:onClickClear(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClear", pSender, event)
end

function FTFilterView_ui:onClickQualityDetail(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickQualityDetail", pSender, event)
end

function FTFilterView_ui:onClickWearDetail(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickWearDetail", pSender, event)
end

function FTFilterView_ui:onClickDetail(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetail", pSender, event)
end

return FTFilterView_ui

