----------------------------
-- Author: Elex
-- Date: 2019-12-19 Thursday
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
local AllianceDuelKingGiftListCell_ui = class("AllianceDuelKingGiftListCell_ui")

--#ui propertys


--#function
function AllianceDuelKingGiftListCell_ui:create(owner, viewType, paramTable)
	local ret = AllianceDuelKingGiftListCell_ui.new()
	CustomUtility:LoadUi("AllianceDuelKingGiftListCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceDuelKingGiftListCell_ui:initLang()
	LabelSmoker:setText(self.m_lblReportTitle, "105519")
	LabelSmoker:setText(self.m_lblCanGiveTips, "624034")
end

function AllianceDuelKingGiftListCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceDuelKingGiftListCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AllianceDuelKingGiftListCell_ui

