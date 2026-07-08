----------------------------
-- Author: Elex
-- Date: 2020-12-21 Monday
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
local FTNewChangeView_ui = class("FTNewChangeView_ui")

--#ui propertys


--#function
function FTNewChangeView_ui:create(owner, viewType, paramTable)
	local ret = FTNewChangeView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FTNewChangeView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTNewChangeView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "9711858")
	LabelSmoker:setText(self.m_pLabelTTF8, "9711880")
end

function FTNewChangeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTNewChangeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTNewChangeView_ui:onClickTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab", pSender, event)
end

function FTNewChangeView_ui:onClickTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab", pSender, event)
end

function FTNewChangeView_ui:onClickTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab", pSender, event)
end

function FTNewChangeView_ui:onClickTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab", pSender, event)
end

function FTNewChangeView_ui:onClickTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab", pSender, event)
end

function FTNewChangeView_ui:onClickTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab", pSender, event)
end

function FTNewChangeView_ui:onClickTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab", pSender, event)
end

function FTNewChangeView_ui:onClickTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab", pSender, event)
end

function FTNewChangeView_ui:onClickFAQ(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFAQ", pSender, event)
end

function FTNewChangeView_ui:onClickFilter(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFilter", pSender, event)
end

return FTNewChangeView_ui

