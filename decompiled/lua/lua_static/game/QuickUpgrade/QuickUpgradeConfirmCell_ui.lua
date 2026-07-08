----------------------------
-- Author: Elex
-- Date: 2017-11-08 Wednesday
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
local QuickUpgradeConfirmCell_ui = class("QuickUpgradeConfirmCell_ui")

--#ui propertys


--#function
function QuickUpgradeConfirmCell_ui:create(owner, viewType)
	local ret = QuickUpgradeConfirmCell_ui.new()
	CustomUtility:LoadUi("QuickUpgradeConfirmCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QuickUpgradeConfirmCell_ui:initLang()
end

function QuickUpgradeConfirmCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuickUpgradeConfirmCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return QuickUpgradeConfirmCell_ui

