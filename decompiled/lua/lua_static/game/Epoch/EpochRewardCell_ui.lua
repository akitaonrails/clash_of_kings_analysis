----------------------------
-- Author: Elex
-- Date: 2021-06-25 Friday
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
local EpochRewardCell_ui = class("EpochRewardCell_ui")

--#ui propertys


--#function
function EpochRewardCell_ui:create(owner, viewType, paramTable)
	local ret = EpochRewardCell_ui.new()
	CustomUtility:LoadUi("EpochRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EpochRewardCell_ui:initLang()
end

function EpochRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EpochRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return EpochRewardCell_ui

