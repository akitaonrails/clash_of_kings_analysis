----------------------------
-- Author: Elex
-- Date: 2023-07-05 Wednesday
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
local DoubleDragonGarrisonCell_ui = class("DoubleDragonGarrisonCell_ui")

--#ui propertys


--#function
function DoubleDragonGarrisonCell_ui:create(owner, viewType, paramTable)
	local ret = DoubleDragonGarrisonCell_ui.new()
	CustomUtility:LoadUi("DoubleDragonGarrisonCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DoubleDragonGarrisonCell_ui:initLang()
end

function DoubleDragonGarrisonCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DoubleDragonGarrisonCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DoubleDragonGarrisonCell_ui:onButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonClick", pSender, event)
end

function DoubleDragonGarrisonCell_ui:onButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonClick", pSender, event)
end

function DoubleDragonGarrisonCell_ui:onActiveGarrisonBuildingClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onActiveGarrisonBuildingClick", pSender, event)
end

return DoubleDragonGarrisonCell_ui

