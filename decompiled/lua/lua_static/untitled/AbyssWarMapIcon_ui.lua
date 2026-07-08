----------------------------
-- Author: Elex
-- Date: 2026-01-21 Wednesday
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
local AbyssWarMapIcon_ui = class("AbyssWarMapIcon_ui")

--#ui propertys


--#function
function AbyssWarMapIcon_ui:create(owner, viewType, paramTable)
	local ret = AbyssWarMapIcon_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("AbyssWarMapIcon.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AbyssWarMapIcon_ui:initLang()
end

function AbyssWarMapIcon_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AbyssWarMapIcon_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AbyssWarMapIcon_ui:onButtonInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonInfo", pSender, event)
end

return AbyssWarMapIcon_ui

