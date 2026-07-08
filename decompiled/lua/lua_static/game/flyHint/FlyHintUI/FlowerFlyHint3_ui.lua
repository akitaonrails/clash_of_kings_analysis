----------------------------
-- Author: Elex
-- Date: 2020-08-06 Thursday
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
local FlowerFlyHint3_ui = class("FlowerFlyHint3_ui")

--#ui propertys


--#function
function FlowerFlyHint3_ui:create(owner, viewType, paramTable)
	local ret = FlowerFlyHint3_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FlowerFlyHint3.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FlowerFlyHint3_ui:initLang()
end

function FlowerFlyHint3_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FlowerFlyHint3_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FlowerFlyHint3_ui

