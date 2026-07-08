----------------------------
-- Author: Elex
-- Date: 2023-06-20 Tuesday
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
local CityDefenseBookSelectCell_ui = class("CityDefenseBookSelectCell_ui")

--#ui propertys


--#function
function CityDefenseBookSelectCell_ui:create(owner, viewType, paramTable)
	local ret = CityDefenseBookSelectCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("CityDefenseBookSelectCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CityDefenseBookSelectCell_ui:initLang()
end

function CityDefenseBookSelectCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CityDefenseBookSelectCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CityDefenseBookSelectCell_ui

