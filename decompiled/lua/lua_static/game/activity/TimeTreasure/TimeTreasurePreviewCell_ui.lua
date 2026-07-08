-- @Author: tangwen
-- @Date:   2019-06-06 14:03:43
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-06-18 11:58:57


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
local TimeTreasurePreviewCell_ui = class("TimeTreasurePreviewCell_ui")

--#ui propertys


--#function
function TimeTreasurePreviewCell_ui:create(owner, viewType, paramTable)
	local ret = TimeTreasurePreviewCell_ui.new()
	CustomUtility:LoadUi("TimeTreasurePreviewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	return ret
end

function TimeTreasurePreviewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TimeTreasurePreviewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TimeTreasurePreviewCell_ui:onCleanup()
	NodeSmoker:forwardFunction(self, "onCleanup")
end


return TimeTreasurePreviewCell_ui

