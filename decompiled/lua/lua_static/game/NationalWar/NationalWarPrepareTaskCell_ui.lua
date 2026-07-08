----------------------------
-- Author: Elex
-- Date: 2019-07-12 Friday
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
local NationalWarPrepareTaskCell_ui = class("NationalWarPrepareTaskCell_ui")

--#ui propertys


--#function
function NationalWarPrepareTaskCell_ui:create(owner, viewType, paramTable)
	local ret = NationalWarPrepareTaskCell_ui.new()
	CustomUtility:LoadUi("NationalWarPrepareTaskCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NationalWarPrepareTaskCell_ui:initLang()
end

function NationalWarPrepareTaskCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NationalWarPrepareTaskCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NationalWarPrepareTaskCell_ui

