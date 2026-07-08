----------------------------
-- Author: Elex
-- Date: 2019-06-03 Monday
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
local CrossServerPayInfoCell_ui = class("CrossServerPayInfoCell_ui")

--#ui propertys


--#function
function CrossServerPayInfoCell_ui:create(owner, viewType, paramTable)
	local ret = CrossServerPayInfoCell_ui.new()
	CustomUtility:LoadUi("CrossServerPayInfoCell.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CrossServerPayInfoCell_ui:initLang()
end

function CrossServerPayInfoCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CrossServerPayInfoCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CrossServerPayInfoCell_ui

