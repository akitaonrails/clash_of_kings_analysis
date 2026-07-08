----------------------------
-- Author: Elex
-- Date: 2023-12-11 Monday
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
local GoodsLockItemCell_ui = class("GoodsLockItemCell_ui")

--#ui propertys


--#function
function GoodsLockItemCell_ui:create(owner, viewType, paramTable)
	local ret = GoodsLockItemCell_ui.new()
	CustomUtility:LoadUi("GoodsLockItemCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GoodsLockItemCell_ui:initLang()
end

function GoodsLockItemCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GoodsLockItemCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return GoodsLockItemCell_ui

