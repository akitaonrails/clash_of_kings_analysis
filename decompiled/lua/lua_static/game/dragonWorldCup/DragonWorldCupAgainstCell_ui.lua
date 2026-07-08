----------------------------
-- Author: Elex
-- Date: 2017-08-10 16:17:39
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
local DragonWorldCupAgainstCell_ui = class("DragonWorldCupAgainstCell_ui")

--#ui propertys


--#function
function DragonWorldCupAgainstCell_ui:create(owner, viewType)
	local ret = DragonWorldCupAgainstCell_ui.new()
	CustomUtility:DoRes(515, true)
	CustomUtility:LoadUi("DragonWorldCupAgainstCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonWorldCupAgainstCell_ui:initLang()
end

function DragonWorldCupAgainstCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonWorldCupAgainstCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonWorldCupAgainstCell_ui:onLiveClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLiveClick", pSender, event)
end

return DragonWorldCupAgainstCell_ui

