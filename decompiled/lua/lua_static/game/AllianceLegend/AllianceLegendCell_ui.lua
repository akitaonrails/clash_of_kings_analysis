----------------------------
-- Author: Elex
-- Date: 2019-01-23 Wednesday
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
local AllianceLegendCell_ui = class("AllianceLegendCell_ui")

--#ui propertys


--#function
function AllianceLegendCell_ui:create(owner, viewType, paramTable)
	local ret = AllianceLegendCell_ui.new()
	CustomUtility:DoRes(100, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("AllianceLegendCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceLegendCell_ui:initLang()
end

function AllianceLegendCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceLegendCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceLegendCell_ui:onGoToBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoToBtnClick", pSender, event)
end

return AllianceLegendCell_ui

