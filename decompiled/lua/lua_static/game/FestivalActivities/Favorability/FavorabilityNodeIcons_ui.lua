----------------------------
-- Author: Elex
-- Date: 2019-06-13 Thursday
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
local FavorabilityNodeIcons_ui = class("FavorabilityNodeIcons_ui")

--#ui propertys


--#function
function FavorabilityNodeIcons_ui:create(owner, viewType, paramTable)
	local ret = FavorabilityNodeIcons_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesNodeIcons.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FavorabilityNodeIcons_ui:initLang()
end

function FavorabilityNodeIcons_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FavorabilityNodeIcons_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FavorabilityNodeIcons_ui:onBtn1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn1Click", pSender, event)
end

function FavorabilityNodeIcons_ui:onBtn2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtn2Click", pSender, event)
end

return FavorabilityNodeIcons_ui

