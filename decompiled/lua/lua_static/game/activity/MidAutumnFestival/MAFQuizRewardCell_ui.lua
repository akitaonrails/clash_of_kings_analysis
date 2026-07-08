----------------------------
-- Author: Elex
-- Date: 2018-09-17 Monday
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
local MAFQuizRewardCell_ui = class("MAFQuizRewardCell_ui")

--#ui propertys


--#function
function MAFQuizRewardCell_ui:create(owner, viewType, paramTable)
	local ret = MAFQuizRewardCell_ui.new()
	CustomUtility:LoadUi("MAFQuizRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MAFQuizRewardCell_ui:initLang()
end

function MAFQuizRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MAFQuizRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return MAFQuizRewardCell_ui

