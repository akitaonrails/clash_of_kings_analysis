----------------------------
-- Author: Elex
-- Date: 2025-07-16 Wednesday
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
local FurnaceItemCell_ui = class("FurnaceItemCell_ui")

--#ui propertys


--#function
function FurnaceItemCell_ui:create(owner, viewType, paramTable)
	local ret = FurnaceItemCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FurnaceItemCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FurnaceItemCell_ui:initLang()
end

function FurnaceItemCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FurnaceItemCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FurnaceItemCell_ui:onControlClean(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlClean", pSender, event)
end

return FurnaceItemCell_ui

