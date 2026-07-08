----------------------------
-- Author: Elex
-- Date: 2023-12-12 Tuesday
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
local ChristmasSockRewardCell_ui = class("ChristmasSockRewardCell_ui")

--#ui propertys


--#function
function ChristmasSockRewardCell_ui:create(owner, viewType, paramTable)
	local ret = ChristmasSockRewardCell_ui.new()
	CustomUtility:LoadUi("ChristmasSockRwdCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChristmasSockRewardCell_ui:initLang()
end

function ChristmasSockRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChristmasSockRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ChristmasSockRewardCell_ui

