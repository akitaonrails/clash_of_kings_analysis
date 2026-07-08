----------------------------
-- Author: Elex
-- Date: 2025-02-11 Tuesday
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
local BattlePassLevelCell_ui = class("BattlePassLevelCell_ui")

--#ui propertys


--#function
function BattlePassLevelCell_ui:create(owner, viewType, paramTable)
	local ret = BattlePassLevelCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("BattlePassLevelCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BattlePassLevelCell_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF50, "164236")
	LabelSmoker:setText(self.m_pLabelTTF45, "164234")
	LabelSmoker:setText(self.m_pLabelTTF51, "164236")
	LabelSmoker:setText(self.m_pLabelTTF46, "164234")
	LabelSmoker:setText(self.m_pLabelTTF52, "164236")
	LabelSmoker:setText(self.m_pLabelTTF47, "164234")
end

function BattlePassLevelCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BattlePassLevelCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BattlePassLevelCell_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function BattlePassLevelCell_ui:onClickBtnLock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnLock", pSender, event)
end

function BattlePassLevelCell_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function BattlePassLevelCell_ui:onClickBtnLock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnLock", pSender, event)
end

function BattlePassLevelCell_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

return BattlePassLevelCell_ui

