----------------------------
-- Author: Elex
-- Date: 2024-03-12 Tuesday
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
local DigTreasureRecordCell_ui = class("DigTreasureRecordCell_ui")

--#ui propertys


--#function
function DigTreasureRecordCell_ui:create(owner, viewType, paramTable)
	local ret = DigTreasureRecordCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("DigTreasureRecordCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DigTreasureRecordCell_ui:initLang()
end

function DigTreasureRecordCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DigTreasureRecordCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DigTreasureRecordCell_ui

