----------------------------
-- Author: Elex
-- Date: 2026-06-23 Tuesday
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
local StageTaskNARewardCell_ui = class("StageTaskNARewardCell_ui")

--#ui propertys


--#function
function StageTaskNARewardCell_ui:create(owner, viewType, paramTable)
	local ret = StageTaskNARewardCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("StageTaskNARewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function StageTaskNARewardCell_ui:initLang()
end

function StageTaskNARewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StageTaskNARewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return StageTaskNARewardCell_ui

