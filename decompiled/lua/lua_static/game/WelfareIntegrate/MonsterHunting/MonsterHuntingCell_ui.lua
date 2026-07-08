----------------------------
-- Author: Elex
-- Date: 2025-07-31 Thursday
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
local MonsterHuntingCell_ui = class("MonsterHuntingCell_ui")

--#ui propertys


--#function
function MonsterHuntingCell_ui:create(owner, viewType, paramTable)
	local ret = MonsterHuntingCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("MonsterHuntingCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MonsterHuntingCell_ui:initLang()
	LabelSmoker:setText(self.m_lbDesc, "101174")
	ButtonSmoker:setText(self.m_getBtn, "101313")
end

function MonsterHuntingCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MonsterHuntingCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MonsterHuntingCell_ui:onControlBlock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlBlock", pSender, event)
end

function MonsterHuntingCell_ui:onClickReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReward", pSender, event)
end

return MonsterHuntingCell_ui

