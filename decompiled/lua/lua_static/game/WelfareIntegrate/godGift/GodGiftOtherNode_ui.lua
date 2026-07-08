----------------------------
-- Author: Elex
-- Date: 2019-11-18 Monday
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
local GodGiftOtherNode_ui = class("GodGiftOtherNode_ui")

--#ui propertys


--#function
function GodGiftOtherNode_ui:create(owner, viewType, paramTable)
	local ret = GodGiftOtherNode_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("GodGiftOtherNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GodGiftOtherNode_ui:initLang()
	ButtonSmoker:setText(self.m_btnSignMore, "9461127")
end

function GodGiftOtherNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GodGiftOtherNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GodGiftOtherNode_ui:onClickSign(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSign", pSender, event)
end

function GodGiftOtherNode_ui:onClickWish(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickWish", pSender, event)
end

function GodGiftOtherNode_ui:onClickReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReward", pSender, event)
end

function GodGiftOtherNode_ui:onClickBuySignMore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuySignMore", pSender, event)
end

function GodGiftOtherNode_ui:onControlButton49(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton49", pSender, event)
end

function GodGiftOtherNode_ui:onClickInvite(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInvite", pSender, event)
end

function GodGiftOtherNode_ui:onClickHide(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHide", pSender, event)
end

return GodGiftOtherNode_ui

