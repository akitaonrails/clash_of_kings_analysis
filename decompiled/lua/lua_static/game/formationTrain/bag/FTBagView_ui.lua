----------------------------
-- Author: Elex
-- Date: 2020-06-12 Friday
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
local FTBagView_ui = class("FTBagView_ui")

--#ui propertys


--#function
function FTBagView_ui:create(owner, viewType, paramTable)
	local ret = FTBagView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FTBagView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTBagView_ui:initLang()
	LabelSmoker:setText(self.m_lblTotal, "9711880")
	LabelSmoker:setText(self.m_lblSuit, "9711881")
	LabelSmoker:setText(self.m_pLabelTTF31, "9711878")
	LabelSmoker:setText(self.m_titleTxt, "9711884")
	ButtonSmoker:setText(self.m_btnBreak, "9711882")
	ButtonSmoker:setText(self.m_btnWear, "9711883")
end

function FTBagView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTBagView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTBagView_ui:onClickTotal(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTotal", pSender, event)
end

function FTBagView_ui:onClickSuit(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSuit", pSender, event)
end

function FTBagView_ui:onClickLockAll(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLockAll", pSender, event)
end

function FTBagView_ui:onClickFilter(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFilter", pSender, event)
end

function FTBagView_ui:onClickBreakAll(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBreakAll", pSender, event)
end

function FTBagView_ui:onClickWear(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickWear", pSender, event)
end

function FTBagView_ui:onClickFAQ(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFAQ", pSender, event)
end

return FTBagView_ui

