----------------------------
-- Author: Elex
-- Date: 2020-06-01 Monday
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
local ScienceTreeCell_ui = class("ScienceTreeCell_ui")

--#ui propertys


--#function
function ScienceTreeCell_ui:create(owner, viewType, paramTable)
	local ret = ScienceTreeCell_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:LoadUi("WorldCraftTreeCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ScienceTreeCell_ui:initLang()
end

function ScienceTreeCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ScienceTreeCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return ScienceTreeCell_ui

