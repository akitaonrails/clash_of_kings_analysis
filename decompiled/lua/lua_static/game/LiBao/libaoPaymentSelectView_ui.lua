----------------------------
-- Author: Elex
-- Date: 2025-12-03 Wednesday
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
local libaoPaymentSelectView_ui = class("libaoPaymentSelectView_ui")

--#ui propertys


--#function
function libaoPaymentSelectView_ui:create(owner, viewType, paramTable)
	local ret = libaoPaymentSelectView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("libaoPaymentSelectView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function libaoPaymentSelectView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF2, "177134")
	ButtonSmoker:setText(self.m_pButtonNew, "177135")
	ButtonSmoker:setText(self.m_pButtonOld, "177136")
end

function libaoPaymentSelectView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function libaoPaymentSelectView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function libaoPaymentSelectView_ui:onButtonNew(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonNew", pSender, event)
end

function libaoPaymentSelectView_ui:onButtonOld(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonOld", pSender, event)
end

return libaoPaymentSelectView_ui

