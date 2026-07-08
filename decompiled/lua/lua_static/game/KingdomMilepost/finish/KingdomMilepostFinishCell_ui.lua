----------------------------
-- Author: Elex
-- Date: 2022-07-22 Friday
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
local KingdomMilepostFinishCell_ui = class("KingdomMilepostFinishCell_ui")

--#ui propertys


--#function
function KingdomMilepostFinishCell_ui:create(owner, viewType, paramTable)
	local ret = KingdomMilepostFinishCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("KingdomMilepostFinishCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingdomMilepostFinishCell_ui:initLang()
end

function KingdomMilepostFinishCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingdomMilepostFinishCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return KingdomMilepostFinishCell_ui

