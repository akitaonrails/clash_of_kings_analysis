----------------------------
-- Author: Elex
-- Date: 2020-02-26 Wednesday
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
local AllianceDuelTVCell_ui = class("AllianceDuelTVCell_ui")

--#ui propertys


--#function
function AllianceDuelTVCell_ui:create(owner, viewType, paramTable)
	local ret = AllianceDuelTVCell_ui.new()
	CustomUtility:DoRes(208, true)
	CustomUtility:DoRes(516, true)
	CustomUtility:LoadUi("AllianceDuelTVCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceDuelTVCell_ui:initLang()
	LabelSmoker:setText(self.m_lblReportTitle, "105519")
	LabelSmoker:setText(self.m_lblDes, "624027")
end

function AllianceDuelTVCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceDuelTVCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceDuelTVCell_ui:onClickThumb(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickThumb", pSender, event)
end

return AllianceDuelTVCell_ui

