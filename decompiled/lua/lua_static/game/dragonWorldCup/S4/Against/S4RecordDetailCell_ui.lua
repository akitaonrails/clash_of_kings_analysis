----------------------------
-- Author: Elex
-- Date: 2021-04-21 Wednesday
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
local S4RecordDetailCell_ui = class("S4RecordDetailCell_ui")

--#ui propertys


--#function
function S4RecordDetailCell_ui:create(owner, viewType, paramTable)
	local ret = S4RecordDetailCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonWorldCupS4RecordDetailCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function S4RecordDetailCell_ui:initLang()
	LabelSmoker:setText(self.m_lblDes1, "105300")
	LabelSmoker:setText(self.m_lblDes2, "10200475")
	LabelSmoker:setText(self.m_lblDes3, "10200476")
	LabelSmoker:setText(self.m_lblDes4, "10200477")
	LabelSmoker:setText(self.m_lblDes5, "10200478")
end

function S4RecordDetailCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function S4RecordDetailCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return S4RecordDetailCell_ui

