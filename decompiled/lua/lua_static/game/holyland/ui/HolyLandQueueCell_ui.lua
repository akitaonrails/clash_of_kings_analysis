----------------------------
-- Author: Elex
-- Date: 2025-03-24 Monday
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
local HolyLandQueueCell_ui = class("HolyLandQueueCell_ui")

--#ui propertys


--#function
function HolyLandQueueCell_ui:create(owner, viewType, paramTable)
	local ret = HolyLandQueueCell_ui.new()
	CustomUtility:LoadUi("HolyLandQueueCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandQueueCell_ui:initLang()
end

function HolyLandQueueCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandQueueCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HolyLandQueueCell_ui

