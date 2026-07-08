----------------------------
-- Author: Elex
-- Date: 2020-02-07 Friday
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
local AllStoreCivilizationCell_ui = class("AllStoreCivilizationCell_ui")

--#ui propertys


--#function
function AllStoreCivilizationCell_ui:create(owner, viewType, paramTable)
	local ret = AllStoreCivilizationCell_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("AllStoreCivilizationCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllStoreCivilizationCell_ui:initLang()
end

function AllStoreCivilizationCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllStoreCivilizationCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllStoreCivilizationCell_ui:onBuyButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButtonClick", pSender, event)
end

return AllStoreCivilizationCell_ui

