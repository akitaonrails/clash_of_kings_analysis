----------------------------
-- Author: Elex
-- Date: 2025-01-07 Tuesday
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
local OLegendChapterTaskCell_ui = class("OLegendChapterTaskCell_ui")

--#ui propertys


--#function
function OLegendChapterTaskCell_ui:create(owner, viewType, paramTable)
	local ret = OLegendChapterTaskCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("OLegendChapterTaskCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OLegendChapterTaskCell_ui:initLang()
	LabelSmoker:setText(self.m_lblReward, "102139")
	ButtonSmoker:setText(self.m_btnGo, "106228")
end

function OLegendChapterTaskCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OLegendChapterTaskCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OLegendChapterTaskCell_ui:onCollectClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCollectClicked", pSender, event)
end

function OLegendChapterTaskCell_ui:onClickGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGo", pSender, event)
end

return OLegendChapterTaskCell_ui

