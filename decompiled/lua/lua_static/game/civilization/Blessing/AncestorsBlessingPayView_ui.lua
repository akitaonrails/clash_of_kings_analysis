----------------------------
-- Author: Elex
-- Date: 2025-04-14 Monday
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
local AncestorsBlessingPayView_ui = class("AncestorsBlessingPayView_ui")

--#ui propertys


--#function
function AncestorsBlessingPayView_ui:create(owner, viewType, paramTable)
	local ret = AncestorsBlessingPayView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("AncestorsBlessingPayView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AncestorsBlessingPayView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "664015")
	LabelSmoker:setText(self.m_pLabelTTF53, "102148")
	LabelSmoker:setText(self.m_lableGet1, "623083")
	LabelSmoker:setText(self.m_pLabelTTF54, "102148")
	LabelSmoker:setText(self.m_lableGet2, "623083")
end

function AncestorsBlessingPayView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestorsBlessingPayView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AncestorsBlessingPayView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function AncestorsBlessingPayView_ui:onClickBtnVip1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnVip1", pSender, event)
end

function AncestorsBlessingPayView_ui:onClickBtnVip2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnVip2", pSender, event)
end

return AncestorsBlessingPayView_ui

