----------------------------
-- Author: Elex
-- Date: 2018-09-12 Wednesday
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
local MagicWearTitleCell_ui = class("MagicWearTitleCell_ui")

--#ui propertys


--#function
function MagicWearTitleCell_ui:create(owner, viewType, paramTable)
	local ret = MagicWearTitleCell_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("MagicWearTitleCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MagicWearTitleCell_ui:initLang()
end

function MagicWearTitleCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicWearTitleCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MagicWearTitleCell_ui:onTitleClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTitleClick", pSender, event)
end

return MagicWearTitleCell_ui

