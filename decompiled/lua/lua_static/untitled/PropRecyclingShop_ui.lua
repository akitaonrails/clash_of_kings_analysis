----------------------------
-- Author: Elex
-- Date: 2025-06-05 Thursday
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
local PropRecyclingShop_ui = class("PropRecyclingShop_ui")

--#ui propertys


--#function
function PropRecyclingShop_ui:create(owner, viewType, paramTable)
	local ret = PropRecyclingShop_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("PropRecyclingShop.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PropRecyclingShop_ui:initLang()
end

function PropRecyclingShop_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PropRecyclingShop_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return PropRecyclingShop_ui

