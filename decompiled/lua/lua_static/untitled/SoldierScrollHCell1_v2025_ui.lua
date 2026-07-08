----------------------------
-- Author: Elex
-- Date: 2025-05-20 Tuesday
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
local SoldierScrollHCell1_v2025_ui = class("SoldierScrollHCell1_v2025_ui")

--#ui propertys


--#function
function SoldierScrollHCell1_v2025_ui:create(owner, viewType, paramTable)
	local ret = SoldierScrollHCell1_v2025_ui.new()
	CustomUtility:DoRes(202, true)
	CustomUtility:DoRes(510, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SoldierScrollHCell1_v2025.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SoldierScrollHCell1_v2025_ui:initLang()
end

function SoldierScrollHCell1_v2025_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SoldierScrollHCell1_v2025_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SoldierScrollHCell1_v2025_ui:onUpgradeButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUpgradeButtonClick", pSender, event)
end

return SoldierScrollHCell1_v2025_ui

