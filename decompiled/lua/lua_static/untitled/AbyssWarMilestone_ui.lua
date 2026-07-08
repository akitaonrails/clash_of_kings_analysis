----------------------------
-- Author: Elex
-- Date: 2025-12-19 Friday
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
local AbyssWarMilestone_ui = class("AbyssWarMilestone_ui")

--#ui propertys


--#function
function AbyssWarMilestone_ui:create(owner, viewType, paramTable)
	local ret = AbyssWarMilestone_ui.new()
	CustomUtility:LoadUi("AbyssWarMilestone.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AbyssWarMilestone_ui:initLang()
end

function AbyssWarMilestone_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AbyssWarMilestone_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AbyssWarMilestone_ui:onButtonTips(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonTips", pSender, event)
end

return AbyssWarMilestone_ui

