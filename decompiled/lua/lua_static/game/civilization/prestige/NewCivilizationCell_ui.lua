----------------------------
-- Author: Elex
-- Date: 2017-11-02 Thursday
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
local NewCivilizationCell_ui = class("NewCivilizationCell_ui")

--#ui propertys


--#function
function NewCivilizationCell_ui:create(owner, viewType)
	local ret = NewCivilizationCell_ui.new()
	CustomUtility:DoRes(5, true)
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("NewCivilizationCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewCivilizationCell_ui:initLang()
end

function NewCivilizationCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewCivilizationCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NewCivilizationCell_ui

