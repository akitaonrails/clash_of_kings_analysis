----------------------------
-- Author: Elex
-- Date: 2026-01-19 Monday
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
local Anniversary11MainCell_ui = class("Anniversary11MainCell_ui")

--#ui propertys


--#function
function Anniversary11MainCell_ui:create(owner, viewType, paramTable)
	local ret = Anniversary11MainCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("Anniversary11MainCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Anniversary11MainCell_ui:initLang()
end

function Anniversary11MainCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Anniversary11MainCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return Anniversary11MainCell_ui

