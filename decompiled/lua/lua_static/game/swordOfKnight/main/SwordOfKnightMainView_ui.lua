----------------------------
-- Author: Elex
-- Date: 2020-09-18 Friday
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
local SwordOfKnightMainView_ui = class("SwordOfKnightMainView_ui")

--#ui propertys


--#function
function SwordOfKnightMainView_ui:create(owner, viewType, paramTable)
	local ret = SwordOfKnightMainView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SwordOfKnightMainView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SwordOfKnightMainView_ui:initLang()
	LabelSmoker:setText(self.m_btnLabel1, "182074")
	LabelSmoker:setText(self.m_btnLabel2, "140460")
	ButtonSmoker:setText(self.m_bagBtn, "20")
end

function SwordOfKnightMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SwordOfKnightMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SwordOfKnightMainView_ui:onClickBagBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBagBtn", pSender, event)
end

function SwordOfKnightMainView_ui:onClickBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn1", pSender, event)
end

function SwordOfKnightMainView_ui:onClickBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn2", pSender, event)
end

function SwordOfKnightMainView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function SwordOfKnightMainView_ui:onClickFaqBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFaqBtn", pSender, event)
end

function SwordOfKnightMainView_ui:onClickTipsBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTipsBtn", pSender, event)
end

return SwordOfKnightMainView_ui

