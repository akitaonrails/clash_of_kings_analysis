----------------------------
-- Author: Elex
-- Date: 2025-09-25 Thursday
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
local BattleBookMainCell_ui = class("BattleBookMainCell_ui")

--#ui propertys


--#function
function BattleBookMainCell_ui:create(owner, viewType, paramTable)
	local ret = BattleBookMainCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("BattleBookMainCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BattleBookMainCell_ui:initLang()
	LabelSmoker:setText(self.m_lbadd1, "361028")
	LabelSmoker:setText(self.m_lbadd2, "361028")
	LabelSmoker:setText(self.m_lbadd3, "361028")
end

function BattleBookMainCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BattleBookMainCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BattleBookMainCell_ui:onClickRename(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRename", pSender, event)
end

function BattleBookMainCell_ui:onClickRename(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRename", pSender, event)
end

function BattleBookMainCell_ui:onClickRename(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRename", pSender, event)
end

return BattleBookMainCell_ui

