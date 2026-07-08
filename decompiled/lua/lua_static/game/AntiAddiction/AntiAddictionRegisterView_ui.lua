----------------------------
-- Author: Elex
-- Date: 2026-04-14 Tuesday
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
local AntiAddictionRegisterView_ui = class("AntiAddictionRegisterView_ui")

--#ui propertys


--#function
function AntiAddictionRegisterView_ui:create(owner, viewType, paramTable)
	local ret = AntiAddictionRegisterView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("AntiAddictionRegisterView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AntiAddictionRegisterView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF9, "400002")
	LabelSmoker:setText(self.m_pLabelTTF10, "41599001")
	LabelSmoker:setText(self.m_pLabelTTF13, "400004")
	LabelSmoker:setText(self.m_pLabelTTF11, "400005")
	LabelSmoker:setText(self.m_cdLabel, "400002")
	LabelSmoker:setText(self.m_tipLabel, "41599004")
	ButtonSmoker:setText(self.m_guestBtn, "41599002")
	ButtonSmoker:setText(self.m_kefuBtn, "101204")
	ButtonSmoker:setText(self.m_authenticBtn, "114047")
	ButtonSmoker:setText(self.m_privacyBtn, "4001012")
end

function AntiAddictionRegisterView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AntiAddictionRegisterView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AntiAddictionRegisterView_ui:onClickGuest(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGuest", pSender, event)
end

function AntiAddictionRegisterView_ui:onClickKefu(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickKefu", pSender, event)
end

function AntiAddictionRegisterView_ui:onClickAuthentic(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAuthentic", pSender, event)
end

function AntiAddictionRegisterView_ui:onClickPrivacy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPrivacy", pSender, event)
end

return AntiAddictionRegisterView_ui

