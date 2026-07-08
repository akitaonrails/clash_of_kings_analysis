----------------------------
-- Author: Elex
-- Date: 2026-06-04 Thursday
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
local NewAllianceBossRewardCell_ui = class("NewAllianceBossRewardCell_ui")

--#ui propertys


--#function
function NewAllianceBossRewardCell_ui:create(owner, viewType, paramTable)
	local ret = NewAllianceBossRewardCell_ui.new()
	CustomUtility:LoadUi("NewAllianceBossRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewAllianceBossRewardCell_ui:initLang()
end

function NewAllianceBossRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewAllianceBossRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NewAllianceBossRewardCell_ui

