----------------------------
-- Author: Elex
-- Date: 2025-09-22 Monday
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
local Anniversary11NAMainCell_ui = class("Anniversary11NAMainCell_ui")

--#ui propertys


--#function
function Anniversary11NAMainCell_ui:create(owner, viewType, paramTable)
	local ret = Anniversary11NAMainCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("Anniversary11NAMainCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Anniversary11NAMainCell_ui:initLang()
end

function Anniversary11NAMainCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Anniversary11NAMainCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return Anniversary11NAMainCell_ui

