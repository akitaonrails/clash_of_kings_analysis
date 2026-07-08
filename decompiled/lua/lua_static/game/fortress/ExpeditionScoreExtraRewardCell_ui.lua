----------------------------
-- Author: Elex
-- Date: 2020-07-09 Thursday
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
local ExpeditionScoreExtraRewardCell_ui = class("ExpeditionScoreExtraRewardCell_ui")

--#ui propertys


--#function
function ExpeditionScoreExtraRewardCell_ui:create(owner, viewType, paramTable)
	local ret = ExpeditionScoreExtraRewardCell_ui.new()
	CustomUtility:LoadUi("ExpeditionScoreExtraRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ExpeditionScoreExtraRewardCell_ui:initLang()
end

function ExpeditionScoreExtraRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ExpeditionScoreExtraRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ExpeditionScoreExtraRewardCell_ui

