----------------------------
-- Author: Elex
-- Date: 2025-11-05 Wednesday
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
local HolyLandStageTipsCell_ui = class("HolyLandStageTipsCell_ui")

--#ui propertys


--#function
function HolyLandStageTipsCell_ui:create(owner, viewType, paramTable)
	local ret = HolyLandStageTipsCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("HolyLandStageTipsCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandStageTipsCell_ui:initLang()
end

function HolyLandStageTipsCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandStageTipsCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandStageTipsCell_ui:onControlButton35(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton35", pSender, event)
end

return HolyLandStageTipsCell_ui

