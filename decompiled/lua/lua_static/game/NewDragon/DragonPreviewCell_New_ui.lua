----------------------------
-- Author: Elex
-- Date: 2018-11-12 Monday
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
local DragonPreviewCell_New_ui = class("DragonPreviewCell_New_ui")

--#ui propertys


--#function
function DragonPreviewCell_New_ui:create(owner, viewType, paramTable)
	local ret = DragonPreviewCell_New_ui.new()
	CustomUtility:DoRes(502, true)
	CustomUtility:LoadUi("DragonPreviewCell_New.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonPreviewCell_New_ui:initLang()
end

function DragonPreviewCell_New_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonPreviewCell_New_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonPreviewCell_New_ui

