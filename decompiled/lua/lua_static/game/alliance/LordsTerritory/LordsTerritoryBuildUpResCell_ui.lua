----------------------------
-- Author: Elex
-- Date: 2020-03-11 Wednesday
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
local LordsTerritoryBuildUpResCell_ui = class("LordsTerritoryBuildUpResCell_ui")

--#ui propertys


--#function
function LordsTerritoryBuildUpResCell_ui:create(owner, viewType, paramTable)
	local ret = LordsTerritoryBuildUpResCell_ui.new()
	CustomUtility:LoadUi("LordsTerritoryBuildUpResCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function LordsTerritoryBuildUpResCell_ui:initLang()
	ButtonSmoker:setText(self.m_btnGo, "623565")
end

function LordsTerritoryBuildUpResCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LordsTerritoryBuildUpResCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function LordsTerritoryBuildUpResCell_ui:onClickBtnGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGo", pSender, event)
end

return LordsTerritoryBuildUpResCell_ui

