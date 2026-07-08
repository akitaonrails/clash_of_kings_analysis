----------------------------
-- Author: Elex
-- Date: 2021-08-17 Tuesday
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
local DragonGarrisonCell_ui = class("DragonGarrisonCell_ui")

--#ui propertys


--#function
function DragonGarrisonCell_ui:create(owner, viewType, paramTable)
	local ret = DragonGarrisonCell_ui.new()
	CustomUtility:LoadUi("DragonGarrisonCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonGarrisonCell_ui:initLang()
end

function DragonGarrisonCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonGarrisonCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonGarrisonCell_ui:onButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonClick", pSender, event)
end

return DragonGarrisonCell_ui

