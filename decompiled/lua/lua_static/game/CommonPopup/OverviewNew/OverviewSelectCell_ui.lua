----------------------------
-- Author: Elex
-- Date: 2026-01-08 Thursday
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
local OverviewSelectCell_ui = class("OverviewSelectCell_ui")

--#ui propertys


--#function
function OverviewSelectCell_ui:create(owner, viewType, paramTable)
	local ret = OverviewSelectCell_ui.new()
	CustomUtility:LoadUi("OverviewSelectCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OverviewSelectCell_ui:initLang()
end

function OverviewSelectCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OverviewSelectCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OverviewSelectCell_ui:onClickSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelect", pSender, event)
end

return OverviewSelectCell_ui

