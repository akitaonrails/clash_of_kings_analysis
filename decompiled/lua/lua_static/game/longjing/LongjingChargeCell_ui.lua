----------------------------
-- Author: Elex
-- Date: 2018-09-25 Tuesday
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
local LongjingChargeCell_ui = class("LongjingChargeCell_ui")

--#ui propertys


--#function
function LongjingChargeCell_ui:create(owner, viewType, paramTable)
	local ret = LongjingChargeCell_ui.new()
	CustomUtility:LoadUi("LongjingChargeCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function LongjingChargeCell_ui:initLang()
end

function LongjingChargeCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LongjingChargeCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return LongjingChargeCell_ui

