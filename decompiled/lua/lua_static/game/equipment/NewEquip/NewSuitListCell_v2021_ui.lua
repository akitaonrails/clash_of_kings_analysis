----------------------------
-- Author: Elex
-- Date: 2021-08-11 Wednesday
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
local NewSuitListCell_v2021_ui = class("NewSuitListCell_v2021_ui")

--#ui propertys


--#function
function NewSuitListCell_v2021_ui:create(owner, viewType, paramTable)
	local ret = NewSuitListCell_v2021_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("NewSuitListCell_v2021.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewSuitListCell_v2021_ui:initLang()
end

function NewSuitListCell_v2021_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewSuitListCell_v2021_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NewSuitListCell_v2021_ui

