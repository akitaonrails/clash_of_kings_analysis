----------------------------
-- Author: Elex
-- Date: 2020-03-02 Monday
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
local LordsTerritoryBuildUpView_ui = class("LordsTerritoryBuildUpView_ui")

--#ui propertys


--#function
function LordsTerritoryBuildUpView_ui:create(owner, viewType, paramTable)
	local ret = LordsTerritoryBuildUpView_ui.new()
	CustomUtility:LoadUi("LordsTerritoryBuildUpView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function LordsTerritoryBuildUpView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "624503")
	LabelSmoker:setText(self.m_lblTips, "624505")
end

function LordsTerritoryBuildUpView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LordsTerritoryBuildUpView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function LordsTerritoryBuildUpView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function LordsTerritoryBuildUpView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

return LordsTerritoryBuildUpView_ui

