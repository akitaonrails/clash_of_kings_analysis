----------------------------
-- Author: Elex
-- Date: 2019-11-07 Thursday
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
local RebateAreaMainCell_ui = class("RebateAreaMainCell_ui")

--#ui propertys


--#function
function RebateAreaMainCell_ui:create(owner, viewType, paramTable)
	local ret = RebateAreaMainCell_ui.new()
	CustomUtility:LoadUi("RebateAreaMainCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RebateAreaMainCell_ui:initLang()
end

function RebateAreaMainCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RebateAreaMainCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return RebateAreaMainCell_ui

