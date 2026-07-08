----------------------------
-- Author: Elex
-- Date: 2020-01-09 Thursday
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
local AllianceActiveRankRewardCell_ui = class("AllianceActiveRankRewardCell_ui")

--#ui propertys


--#function
function AllianceActiveRankRewardCell_ui:create(owner, viewType, paramTable)
	local ret = AllianceActiveRankRewardCell_ui.new()
	CustomUtility:LoadUi("AllianceActiveRankRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceActiveRankRewardCell_ui:initLang()
end

function AllianceActiveRankRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceActiveRankRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AllianceActiveRankRewardCell_ui

