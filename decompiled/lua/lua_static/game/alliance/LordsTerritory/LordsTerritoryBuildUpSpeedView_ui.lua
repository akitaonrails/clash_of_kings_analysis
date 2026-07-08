----------------------------
-- Author: Elex
-- Date: 2020-03-24 Tuesday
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
local LordsTerritoryBuildUpSpeedView_ui = class("LordsTerritoryBuildUpSpeedView_ui")

--#ui propertys


--#function
function LordsTerritoryBuildUpSpeedView_ui:create(owner, viewType, paramTable)
	local ret = LordsTerritoryBuildUpSpeedView_ui.new()
	CustomUtility:LoadUi("LordsTerritoryBuildUpSpeedView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function LordsTerritoryBuildUpSpeedView_ui:initLang()
	LabelSmoker:setText(self.m_lblLvMax, "624543")
	LabelSmoker:setText(self.m_lblUp, "10010018")
	ButtonSmoker:setText(self.m_btnSpeed, "104903")
end

function LordsTerritoryBuildUpSpeedView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LordsTerritoryBuildUpSpeedView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function LordsTerritoryBuildUpSpeedView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function LordsTerritoryBuildUpSpeedView_ui:onClickImmediatelySpeedBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickImmediatelySpeedBtn", pSender, event)
end

function LordsTerritoryBuildUpSpeedView_ui:onClickSpeedBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSpeedBtn", pSender, event)
end

return LordsTerritoryBuildUpSpeedView_ui

