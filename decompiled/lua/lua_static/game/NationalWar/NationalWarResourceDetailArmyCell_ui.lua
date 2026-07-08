----------------------------
-- Author: Elex
-- Date: 2019-05-27 Monday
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
local NationalWarResourceDetailArmyCell_ui = class("NationalWarResourceDetailArmyCell_ui")

--#ui propertys


--#function
function NationalWarResourceDetailArmyCell_ui:create(owner, viewType, paramTable)
	local ret = NationalWarResourceDetailArmyCell_ui.new()
	CustomUtility:LoadUi("NationalWarResourceDetailArmyCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NationalWarResourceDetailArmyCell_ui:initLang()
end

function NationalWarResourceDetailArmyCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NationalWarResourceDetailArmyCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NationalWarResourceDetailArmyCell_ui

