----------------------------
-- Author: Elex
-- Date: 2020-06-11 Thursday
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
local FTChangeView_ui = class("FTChangeView_ui")

--#ui propertys


--#function
function FTChangeView_ui:create(owner, viewType, paramTable)
	local ret = FTChangeView_ui.new()
	CustomUtility:DoRes(305, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FTChangeView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTChangeView_ui:initLang()
	LabelSmoker:setText(self.m_rightNone, "9712314")
	LabelSmoker:setText(self.m_titleCenter, "9711880")
	LabelSmoker:setText(self.m_titleTxt, "9700201")
end

function FTChangeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTChangeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTChangeView_ui:onBtnSwap(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSwap", pSender, event)
end

function FTChangeView_ui:onClickDone(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDone", pSender, event)
end

function FTChangeView_ui:onClickSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelect", pSender, event)
end

function FTChangeView_ui:onClickBreak(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBreak", pSender, event)
end

function FTChangeView_ui:onClickFAQ(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFAQ", pSender, event)
end

return FTChangeView_ui

