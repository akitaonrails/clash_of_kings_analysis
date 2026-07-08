----------------------------
-- Author: Elex
-- Date: 2025-09-17 Wednesday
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
local BattlePassChestNew_ui = class("BattlePassChestNew_ui")

--#ui propertys


--#function
function BattlePassChestNew_ui:create(owner, viewType, paramTable)
	local ret = BattlePassChestNew_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("BattlePassChestView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BattlePassChestNew_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "660031")
	LabelSmoker:setText(self.m_pLabelTTF114, "660042")
	LabelSmoker:setText(self.m_pTip2, "660502")
	ButtonSmoker:setText(self.m_pMoreBtn, "102162")
end

function BattlePassChestNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BattlePassChestNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BattlePassChestNew_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function BattlePassChestNew_ui:onBtnMore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnMore", pSender, event)
end

function BattlePassChestNew_ui:onPreviewClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPreviewClicked", pSender, event)
end

function BattlePassChestNew_ui:onAvatarClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAvatarClicked", pSender, event)
end

function BattlePassChestNew_ui:onOpenOneClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOpenOneClicked", pSender, event)
end

function BattlePassChestNew_ui:onOpenTenClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOpenTenClicked", pSender, event)
end

function BattlePassChestNew_ui:onAddChestClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddChestClicked", pSender, event)
end

function BattlePassChestNew_ui:onAddKeyClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddKeyClicked", pSender, event)
end

function BattlePassChestNew_ui:onSynthetizeKeyClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSynthetizeKeyClicked", pSender, event)
end

return BattlePassChestNew_ui

