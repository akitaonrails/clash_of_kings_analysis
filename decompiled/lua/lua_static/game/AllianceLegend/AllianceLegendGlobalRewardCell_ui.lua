----------------------------
-- Author: Elex
-- Date: 2019-02-11 Monday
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
local AllianceLegendGlobalRewardCell_ui = class("AllianceLegendGlobalRewardCell_ui")

--#ui propertys


--#function
function AllianceLegendGlobalRewardCell_ui:create(owner, viewType, paramTable)
	local ret = AllianceLegendGlobalRewardCell_ui.new()
	CustomUtility:LoadUi("AllianceLegendGlobalRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceLegendGlobalRewardCell_ui:initLang()
end

function AllianceLegendGlobalRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceLegendGlobalRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AllianceLegendGlobalRewardCell_ui

