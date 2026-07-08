----------------------------
-- Author: Elex
-- Date: 2026-01-23 Friday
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
local SBFCampSelectItem_ui = class("SBFCampSelectItem_ui")

--#ui propertys


--#function
function SBFCampSelectItem_ui:create(owner, viewType, paramTable)
	local ret = SBFCampSelectItem_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SBFCampSelectItem.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFCampSelectItem_ui:initLang()
end

function SBFCampSelectItem_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFCampSelectItem_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFCampSelectItem_ui:onButtonApply(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonApply", pSender, event)
end

return SBFCampSelectItem_ui

