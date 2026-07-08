----------------------------
-- Author: Elex
-- Date: 2020-12-04 Friday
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
local DragonBattleS8RecordDetailCell_ui = class("DragonBattleS8RecordDetailCell_ui")

--#ui propertys


--#function
function DragonBattleS8RecordDetailCell_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS8RecordDetailCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS8RecordDetailCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleS8RecordDetailCell_ui:initLang()
	LabelSmoker:setText(self.m_lblDes1, "105300")
	LabelSmoker:setText(self.m_lblDes2, "10200475")
	LabelSmoker:setText(self.m_lblDes3, "10200476")
	LabelSmoker:setText(self.m_lblDes4, "10200477")
	LabelSmoker:setText(self.m_lblDes5, "10200478")
end

function DragonBattleS8RecordDetailCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS8RecordDetailCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonBattleS8RecordDetailCell_ui

