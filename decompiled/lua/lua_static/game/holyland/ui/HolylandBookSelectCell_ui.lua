----------------------------
-- Author: Elex
-- Date: 2025-05-12 Monday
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
local HolylandBookSelectCell_ui = class("HolylandBookSelectCell_ui")

--#ui propertys


--#function
function HolylandBookSelectCell_ui:create(owner, viewType, paramTable)
	local ret = HolylandBookSelectCell_ui.new()
	CustomUtility:LoadUi("HolylandBookSelectCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolylandBookSelectCell_ui:initLang()
end

function HolylandBookSelectCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolylandBookSelectCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HolylandBookSelectCell_ui

