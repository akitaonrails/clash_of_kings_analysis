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
local LordsTerritoryBuildUpCell_ui = class("LordsTerritoryBuildUpCell_ui")

--#ui propertys


--#function
function LordsTerritoryBuildUpCell_ui:create(owner, viewType, paramTable)
	local ret = LordsTerritoryBuildUpCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("LordsTerritoryBuildUpCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function LordsTerritoryBuildUpCell_ui:initLang()
end

function LordsTerritoryBuildUpCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LordsTerritoryBuildUpCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function LordsTerritoryBuildUpCell_ui:onClickUpBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUpBtn", pSender, event)
end

return LordsTerritoryBuildUpCell_ui

