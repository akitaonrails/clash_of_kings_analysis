----------------------------
-- Author: Elex
-- Date: 2026-06-29 Monday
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
local Anniversary12Shop_ui = class("Anniversary12Shop_ui")

--#ui propertys


--#function
function Anniversary12Shop_ui:create(owner, viewType, paramTable)
	local ret = Anniversary12Shop_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("Anniversary12Shop.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Anniversary12Shop_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTime, "133106")
	LabelSmoker:setText(self.m_pLabelTTF7, "52661112")
	LabelSmoker:setText(self.m_redDotDes, "52512710")
end

function Anniversary12Shop_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Anniversary12Shop_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Anniversary12Shop_ui:onClickBtnFaq(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnFaq", pSender, event)
end

function Anniversary12Shop_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function Anniversary12Shop_ui:onGoMainView(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoMainView", pSender, event)
end

function Anniversary12Shop_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function Anniversary12Shop_ui:onBtnRedAll(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRedAll", pSender, event)
end

return Anniversary12Shop_ui

