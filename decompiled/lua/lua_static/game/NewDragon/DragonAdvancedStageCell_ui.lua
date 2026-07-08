----------------------------
-- Author: Elex
-- Date: 2018-05-15 Tuesday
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
local DragonAdvancedStageCell_ui = class("DragonAdvancedStageCell_ui")

--#ui propertys


--#function
function DragonAdvancedStageCell_ui:create(owner, viewType)
	local ret = DragonAdvancedStageCell_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("DragonAdvancedStageCell.ccbi", ret, owner, true, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonAdvancedStageCell_ui:initLang()
end

function DragonAdvancedStageCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonAdvancedStageCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonAdvancedStageCell_ui:onMoreButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onMoreButtonClick", pSender, event)
end

return DragonAdvancedStageCell_ui

