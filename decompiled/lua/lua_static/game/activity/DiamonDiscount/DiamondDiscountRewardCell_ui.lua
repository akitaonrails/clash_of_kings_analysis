----------------------------
-- Author: Elex
-- Date: 2018-11-28 Wednesday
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
local DiamondDiscountRewardCell_ui = class("DiamondDiscountRewardCell_ui")

--#ui propertys


--#function
function DiamondDiscountRewardCell_ui:create(owner, viewType, paramTable)
	local ret = DiamondDiscountRewardCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("DiamondDiscountRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DiamondDiscountRewardCell_ui:initLang()
end

function DiamondDiscountRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DiamondDiscountRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DiamondDiscountRewardCell_ui

