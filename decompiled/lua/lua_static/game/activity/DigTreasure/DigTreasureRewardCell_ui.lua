----------------------------
-- Author: Elex
-- Date: 2024-01-05 Friday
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
local DigTreasureRewardCell_ui = class("DigTreasureRewardCell_ui")

--#ui propertys


--#function
function DigTreasureRewardCell_ui:create(owner, viewType, paramTable)
	local ret = DigTreasureRewardCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DigTreasureRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DigTreasureRewardCell_ui:initLang()
end

function DigTreasureRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DigTreasureRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DigTreasureRewardCell_ui

