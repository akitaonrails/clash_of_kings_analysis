----------------------------
-- Author: Elex
-- Date: 2025-09-22 Monday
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
local BattlePassViewNew_ui = class("BattlePassViewNew_ui")

--#ui propertys


--#function
function BattlePassViewNew_ui:create(owner, viewType, paramTable)
	local ret = BattlePassViewNew_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("BattlePassViewNew.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BattlePassViewNew_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "350236")
	LabelSmoker:setText(self.m_pTitle1, "52666130")
	LabelSmoker:setText(self.m_pTitle2, "664009")
	LabelSmoker:setText(self.m_pTitle3, "664010")
	LabelSmoker:setText(self.m_pTitle4, "664011")
	ButtonSmoker:setText(self.m_pAdvancedTrialBtn, "9441878")
end

function BattlePassViewNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BattlePassViewNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BattlePassViewNew_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function BattlePassViewNew_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function BattlePassViewNew_ui:onAddExpClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddExpClicked", pSender, event)
end

function BattlePassViewNew_ui:onOpenChestClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOpenChestClicked", pSender, event)
end

function BattlePassViewNew_ui:onRewardPreviewClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardPreviewClicked", pSender, event)
end

function BattlePassViewNew_ui:onAdvancedTrialClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAdvancedTrialClicked", pSender, event)
end

return BattlePassViewNew_ui

