----------------------------
-- Author: Elex
-- Date: 2024-07-25 Thursday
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
local SBFRewardCell_ui = class("SBFRewardCell_ui")

--#ui propertys


--#function
function SBFRewardCell_ui:create(owner, viewType, paramTable)
	local ret = SBFRewardCell_ui.new()
	CustomUtility:LoadUi("SBFRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFRewardCell_ui:initLang()
end

function SBFRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SBFRewardCell_ui

