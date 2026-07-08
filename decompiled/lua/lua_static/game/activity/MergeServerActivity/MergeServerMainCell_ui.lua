----------------------------
-- Author: Elex
-- Date: 2019-04-03 Wednesday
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
local MergeServerMainCell_ui = class("MergeServerMainCell_ui")

--#ui propertys


--#function
function MergeServerMainCell_ui:create(owner, viewType, paramTable)
	local ret = MergeServerMainCell_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:LoadUi("MergeServerMainCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MergeServerMainCell_ui:initLang()
end

function MergeServerMainCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MergeServerMainCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return MergeServerMainCell_ui

