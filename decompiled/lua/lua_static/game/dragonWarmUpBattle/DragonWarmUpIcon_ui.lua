----------------------------
-- Author: Elex
-- Date: 2023-07-10 Monday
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
local DragonWarmUpIcon_ui = class("DragonWarmUpIcon_ui")

--#ui propertys


--#function
function DragonWarmUpIcon_ui:create(owner, viewType, paramTable)
	local ret = DragonWarmUpIcon_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:LoadUi("DragonWarmUpBoxNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonWarmUpIcon_ui:initLang()
end

function DragonWarmUpIcon_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonWarmUpIcon_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonWarmUpIcon_ui

