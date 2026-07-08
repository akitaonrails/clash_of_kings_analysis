----------------------------
-- Author: Elex
-- Date: 2022-02-18 Friday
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
local NewCivilizationPopupCell_ui = class("NewCivilizationPopupCell_ui")

--#ui propertys


--#function
function NewCivilizationPopupCell_ui:create(owner, viewType, paramTable)
	local ret = NewCivilizationPopupCell_ui.new()
	CustomUtility:DoRes(5, true)
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("NewCivilizationPopupCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewCivilizationPopupCell_ui:initLang()
end

function NewCivilizationPopupCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewCivilizationPopupCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NewCivilizationPopupCell_ui

