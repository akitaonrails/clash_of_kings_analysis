----------------------------
-- Author: Elex
-- Date: 2019-07-30 Tuesday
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
local MergeServerCommonTaskCell_ui = class("MergeServerCommonTaskCell_ui")

--#ui propertys


--#function
function MergeServerCommonTaskCell_ui:create(owner, viewType, paramTable)
	local ret = MergeServerCommonTaskCell_ui.new()
	CustomUtility:LoadUi("MergeServerCommonTaskCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MergeServerCommonTaskCell_ui:initLang()
end

function MergeServerCommonTaskCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MergeServerCommonTaskCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MergeServerCommonTaskCell_ui:onGetButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetButtonClick", pSender, event)
end

return MergeServerCommonTaskCell_ui

