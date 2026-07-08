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
local BattlePassBoxView_ui = class("BattlePassBoxView_ui")

--#ui propertys


--#function
function BattlePassBoxView_ui:create(owner, viewType, paramTable)
	local ret = BattlePassBoxView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("BattlePassBoxView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BattlePassBoxView_ui:initLang()
	LabelSmoker:setText(self.m_preL, "660042")
	LabelSmoker:setText(self.m_pLabelTTF58, "660502")
	LabelSmoker:setText(self.m_pLabelTTF58, "660502")
	ButtonSmoker:setText(self.m_btnOpen, "176825")
	ButtonSmoker:setText(self.m_pControlButton67, "102162")
	ButtonSmoker:setText(self.m_btnOpenOnce, "176825")
	ButtonSmoker:setText(self.m_btnOpenMany, "176825")
end

function BattlePassBoxView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BattlePassBoxView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BattlePassBoxView_ui:onClickBtnOpen(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOpen", pSender, event)
end

function BattlePassBoxView_ui:onClickBtnBuyBox(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBuyBox", pSender, event)
end

function BattlePassBoxView_ui:onClickBtnBuyKey(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBuyKey", pSender, event)
end

function BattlePassBoxView_ui:onClickBtnBuyKey(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBuyKey", pSender, event)
end

function BattlePassBoxView_ui:onClickBtnComposeKey(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnComposeKey", pSender, event)
end

function BattlePassBoxView_ui:onClickBtnPreview(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnPreview", pSender, event)
end

function BattlePassBoxView_ui:onClickBtnAvatar(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAvatar", pSender, event)
end

function BattlePassBoxView_ui:onClickBtnOpen(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOpen", pSender, event)
end

function BattlePassBoxView_ui:onBtnMore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnMore", pSender, event)
end

function BattlePassBoxView_ui:onClickBtnOpen(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOpen", pSender, event)
end

function BattlePassBoxView_ui:onClickBtnOpenMany(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOpenMany", pSender, event)
end

return BattlePassBoxView_ui

