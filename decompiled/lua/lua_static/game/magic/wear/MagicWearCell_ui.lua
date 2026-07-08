----------------------------
-- Author: Elex
-- Date: 2021-03-01 Monday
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
local MagicWearCell_ui = class("MagicWearCell_ui")

--#ui propertys


--#function
function MagicWearCell_ui:create(owner, viewType, paramTable)
	local ret = MagicWearCell_ui.new()
	CustomUtility:LoadUi("MagicWearCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MagicWearCell_ui:initLang()
end

function MagicWearCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicWearCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MagicWearCell_ui:onWearClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onWearClick", pSender, event)
end

function MagicWearCell_ui:onOffClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOffClick", pSender, event)
end

return MagicWearCell_ui

