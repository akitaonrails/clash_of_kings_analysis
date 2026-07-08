----------------------------
-- Author: Elex
-- Date: 2019-10-17 Thursday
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
local AllianceDuelSoldierInfoCell_ui = class("AllianceDuelSoldierInfoCell_ui")

--#ui propertys


--#function
function AllianceDuelSoldierInfoCell_ui:create(owner, viewType, paramTable)
	local ret = AllianceDuelSoldierInfoCell_ui.new()
	CustomUtility:LoadUi("AllianceDuelSoldierInfoCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceDuelSoldierInfoCell_ui:initLang()
end

function AllianceDuelSoldierInfoCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceDuelSoldierInfoCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AllianceDuelSoldierInfoCell_ui

