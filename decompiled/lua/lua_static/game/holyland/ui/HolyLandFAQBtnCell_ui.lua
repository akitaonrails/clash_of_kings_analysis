----------------------------
-- Author: Elex
-- Date: 2025-06-13 Friday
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
local HolyLandFAQBtnCell_ui = class("HolyLandFAQBtnCell_ui")

--#ui propertys


--#function
function HolyLandFAQBtnCell_ui:create(owner, viewType, paramTable)
	local ret = HolyLandFAQBtnCell_ui.new()
	CustomUtility:LoadUi("HolyLandFAQBtnCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandFAQBtnCell_ui:initLang()
end

function HolyLandFAQBtnCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandFAQBtnCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HolyLandFAQBtnCell_ui

