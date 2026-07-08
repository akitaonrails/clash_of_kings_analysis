----------------------------
-- Author: Elex
-- Date: 2025-06-05 Thursday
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
local HolyLandBPPayView_ui = class("HolyLandBPPayView_ui")

--#ui propertys


--#function
function HolyLandBPPayView_ui:create(owner, viewType, paramTable)
	local ret = HolyLandBPPayView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("HolyLandBPPayView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolyLandBPPayView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "664015")
	LabelSmoker:setText(self.m_pLabelTTF53, "102148")
	LabelSmoker:setText(self.m_lableGet1, "623083")
	LabelSmoker:setText(self.m_pLabelTTF54, "102148")
	LabelSmoker:setText(self.m_lableGet2, "623083")
end

function HolyLandBPPayView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolyLandBPPayView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolyLandBPPayView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function HolyLandBPPayView_ui:onClickBtnVip1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnVip1", pSender, event)
end

function HolyLandBPPayView_ui:onClickBtnVip2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnVip2", pSender, event)
end

return HolyLandBPPayView_ui

