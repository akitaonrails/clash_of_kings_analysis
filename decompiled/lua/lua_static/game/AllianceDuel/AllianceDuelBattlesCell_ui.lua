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
local AllianceDuelBattlesCell_ui = class("AllianceDuelBattlesCell_ui")

--#ui propertys


--#function
function AllianceDuelBattlesCell_ui:create(owner, viewType, paramTable)
	local ret = AllianceDuelBattlesCell_ui.new()
	CustomUtility:DoRes(516, true)
	CustomUtility:LoadUi("AllianceDuelBattlesCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceDuelBattlesCell_ui:initLang()
	LabelSmoker:setText(self.m_lblReportTitle, "105519")
	LabelSmoker:setText(self.m_lblDes, "624027")
end

function AllianceDuelBattlesCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceDuelBattlesCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AllianceDuelBattlesCell_ui

