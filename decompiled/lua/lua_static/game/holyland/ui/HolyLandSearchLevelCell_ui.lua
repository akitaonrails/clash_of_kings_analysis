----------------------------
-- Author: Elex
-- Date: 2025-09-25 Thursday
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
local HolyLandSearchLevelCell_ui = class("HolyLandSearchLevelCell_ui")

--#ui propertys


--#function
function HolyLandSearchLevelCell_ui:create(owner, viewType, paramTable)
	local ret = HolyLandSearchLevelCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("HolyLandSearchLevelCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandSearchLevelCell_ui:initLang()
end

function HolyLandSearchLevelCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandSearchLevelCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandSearchLevelCell_ui:onDumpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDumpClick", pSender, event)
end

return HolyLandSearchLevelCell_ui

