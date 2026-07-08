----------------------------
-- Author: Elex
-- Date: 2020-07-07 Tuesday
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
local AncestorsBlessingRewardCell_ui = class("AncestorsBlessingRewardCell_ui")

--#ui propertys


--#function
function AncestorsBlessingRewardCell_ui:create(owner, viewType, paramTable)
	local ret = AncestorsBlessingRewardCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("AncestorsBlessingRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AncestorsBlessingRewardCell_ui:initLang()
end

function AncestorsBlessingRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestorsBlessingRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AncestorsBlessingRewardCell_ui

