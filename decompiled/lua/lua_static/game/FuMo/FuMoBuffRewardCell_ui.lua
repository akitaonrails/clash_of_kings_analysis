----------------------------
-- Author: Elex
-- Date: 2019-01-04 Friday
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
local FuMoBuffRewardCell_ui = class("FuMoBuffRewardCell_ui")

--#ui propertys


--#function
function FuMoBuffRewardCell_ui:create(owner, viewType, paramTable)
	local ret = FuMoBuffRewardCell_ui.new()
	CustomUtility:LoadUi("FuMoBuffRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FuMoBuffRewardCell_ui:initLang()
end

function FuMoBuffRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FuMoBuffRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FuMoBuffRewardCell_ui

