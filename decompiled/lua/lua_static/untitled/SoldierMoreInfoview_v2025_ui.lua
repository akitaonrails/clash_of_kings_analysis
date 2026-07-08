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
local SoldierMoreInfoview_v2025_ui = class("SoldierMoreInfoview_v2025_ui")

--#ui propertys


--#function
function SoldierMoreInfoview_v2025_ui:create(owner, viewType, paramTable)
	local ret = SoldierMoreInfoview_v2025_ui.new()
	CustomUtility:DoRes(202, true)
	CustomUtility:DoRes(510, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SoldierMoreInfoview_v2025.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SoldierMoreInfoview_v2025_ui:initLang()
end

function SoldierMoreInfoview_v2025_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SoldierMoreInfoview_v2025_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SoldierMoreInfoview_v2025_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function SoldierMoreInfoview_v2025_ui:onOkclick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkclick", pSender, event)
end

function SoldierMoreInfoview_v2025_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function SoldierMoreInfoview_v2025_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

return SoldierMoreInfoview_v2025_ui

