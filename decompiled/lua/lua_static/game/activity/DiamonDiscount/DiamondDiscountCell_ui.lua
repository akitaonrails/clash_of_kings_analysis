----------------------------
-- Author: Elex
-- Date: 2018-12-19 Wednesday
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
local DiamondDiscountCell_ui = class("DiamondDiscountCell_ui")

--#ui propertys


--#function
function DiamondDiscountCell_ui:create(owner, viewType, paramTable)
	local ret = DiamondDiscountCell_ui.new()
	CustomUtility:LoadUi("DiamondDiscountCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DiamondDiscountCell_ui:initLang()
end

function DiamondDiscountCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DiamondDiscountCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DiamondDiscountCell_ui

