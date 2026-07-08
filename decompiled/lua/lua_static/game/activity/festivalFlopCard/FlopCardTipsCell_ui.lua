----------------------------
-- Author: Elex
-- Date: 2018-12-13 Thursday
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
local FlopCardTipsCell_ui = class("FlopCardTipsCell_ui")

--#ui propertys


--#function
function FlopCardTipsCell_ui:create(owner, viewType, paramTable)
	local ret = FlopCardTipsCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("FlopCardTipsCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FlopCardTipsCell_ui:initLang()
end

function FlopCardTipsCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FlopCardTipsCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FlopCardTipsCell_ui

