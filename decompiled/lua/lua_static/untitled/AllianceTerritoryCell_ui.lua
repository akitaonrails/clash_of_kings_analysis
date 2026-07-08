----------------------------
-- Author: Elex
-- Date: 2024-11-29 Friday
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
local AllianceTerritoryCell_ui = class("AllianceTerritoryCell_ui")

--#ui propertys


--#function
function AllianceTerritoryCell_ui:create(owner, viewType, paramTable)
	local ret = AllianceTerritoryCell_ui.new()
	CustomUtility:LoadUi("AllianceTerritoryCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceTerritoryCell_ui:initLang()
end

function AllianceTerritoryCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceTerritoryCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceTerritoryCell_ui:OnPlaceBtnClick1(pSender, event)
	ButtonSmoker:forwardFunction(self, "OnPlaceBtnClick1", pSender, event)
end

function AllianceTerritoryCell_ui:OnPlaceBtnClick2(pSender, event)
	ButtonSmoker:forwardFunction(self, "OnPlaceBtnClick2", pSender, event)
end

function AllianceTerritoryCell_ui:OnPlaceBtnClick3(pSender, event)
	ButtonSmoker:forwardFunction(self, "OnPlaceBtnClick3", pSender, event)
end

return AllianceTerritoryCell_ui

