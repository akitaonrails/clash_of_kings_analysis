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
local MagicWearIconCell_ui = class("MagicWearIconCell_ui")

--#ui propertys


--#function
function MagicWearIconCell_ui:create(owner, viewType, paramTable)
	local ret = MagicWearIconCell_ui.new()
	CustomUtility:LoadUi("MagicWearIconCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MagicWearIconCell_ui:initLang()
end

function MagicWearIconCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicWearIconCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MagicWearIconCell_ui:onClickSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelect", pSender, event)
end

return MagicWearIconCell_ui

