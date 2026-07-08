----------------------------
-- Author: Elex
-- Date: 2021-04-25 Sunday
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
local CraftThroneOccupyTipsView_ui = class("CraftThroneOccupyTipsView_ui")

--#ui propertys


--#function
function CraftThroneOccupyTipsView_ui:create(owner, viewType, paramTable)
	local ret = CraftThroneOccupyTipsView_ui.new()
	CustomUtility:LoadUi("CraftThroneOccupyTipsView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CraftThroneOccupyTipsView_ui:initLang()
end

function CraftThroneOccupyTipsView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CraftThroneOccupyTipsView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CraftThroneOccupyTipsView_ui

