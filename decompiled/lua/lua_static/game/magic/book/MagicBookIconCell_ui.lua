----------------------------
-- Author: Elex
-- Date: 2018-08-17 Friday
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
local MagicBookIconCell_ui = class("MagicBookIconCell_ui")

--#ui propertys


--#function
function MagicBookIconCell_ui:create(owner, viewType, paramTable)
	local ret = MagicBookIconCell_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("MagicBookIconCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MagicBookIconCell_ui:initLang()
end

function MagicBookIconCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicBookIconCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MagicBookIconCell_ui:onTitleClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTitleClick", pSender, event)
end

return MagicBookIconCell_ui

