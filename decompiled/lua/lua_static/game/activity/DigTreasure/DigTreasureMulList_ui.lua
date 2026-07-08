----------------------------
-- Author: Elex
-- Date: 2024-03-14 Thursday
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
local DigTreasureMulList_ui = class("DigTreasureMulList_ui")

--#ui propertys


--#function
function DigTreasureMulList_ui:create(owner, viewType, paramTable)
	local ret = DigTreasureMulList_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("DigtreasureMulList.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DigTreasureMulList_ui:initLang()
end

function DigTreasureMulList_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DigTreasureMulList_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DigTreasureMulList_ui:onControlView(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlView", pSender, event)
end

return DigTreasureMulList_ui

