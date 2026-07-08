----------------------------
-- Author: Elex
-- Date: 2019-12-23 Monday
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
local CityAssistItemCell_ui = class("CityAssistItemCell_ui")

--#ui propertys


--#function
function CityAssistItemCell_ui:create(owner, viewType, paramTable)
	local ret = CityAssistItemCell_ui.new()
	CustomUtility:LoadUi("CityAssistItemCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CityAssistItemCell_ui:initLang()
	LabelSmoker:setText(self.m_labelClose, "400001")
	MarqueeSmoker:setText(self.m_labelCondition, "660900")
end

function CityAssistItemCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CityAssistItemCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CityAssistItemCell_ui

