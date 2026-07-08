----------------------------
-- Author: Elex
-- Date: 2020-05-21 Thursday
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
local CivilizationSkinChangeCell_ui = class("CivilizationSkinChangeCell_ui")

--#ui propertys


--#function
function CivilizationSkinChangeCell_ui:create(owner, viewType, paramTable)
	local ret = CivilizationSkinChangeCell_ui.new()
	CustomUtility:LoadUi("CivilizationSkinChangeCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivilizationSkinChangeCell_ui:initLang()
	LabelSmoker:setText(self.m_lblTitle, "105519")
end

function CivilizationSkinChangeCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationSkinChangeCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return CivilizationSkinChangeCell_ui

