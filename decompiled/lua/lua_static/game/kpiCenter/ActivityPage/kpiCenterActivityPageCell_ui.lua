----------------------------
-- Author: Elex
-- Date: 2023-12-18 Monday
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
local kpiCenterActivityPageCell_ui = class("kpiCenterActivityPageCell_ui")

--#ui propertys


--#function
function kpiCenterActivityPageCell_ui:create(owner, viewType, paramTable)
	local ret = kpiCenterActivityPageCell_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:DoRes(9, true)
	CustomUtility:LoadUi("kpiCenterActivityPageCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function kpiCenterActivityPageCell_ui:initLang()
end

function kpiCenterActivityPageCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function kpiCenterActivityPageCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return kpiCenterActivityPageCell_ui

