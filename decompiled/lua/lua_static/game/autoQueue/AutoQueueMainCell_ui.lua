----------------------------
-- Author: Elex
-- Date: 2019-10-30 Wednesday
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
local AutoQueueMainCell_ui = class("AutoQueueMainCell_ui")

--#ui propertys


--#function
function AutoQueueMainCell_ui:create(owner, viewType, paramTable)
	local ret = AutoQueueMainCell_ui.new()
	CustomUtility:LoadUi("AutoQueueMainCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AutoQueueMainCell_ui:initLang()
end

function AutoQueueMainCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AutoQueueMainCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AutoQueueMainCell_ui

