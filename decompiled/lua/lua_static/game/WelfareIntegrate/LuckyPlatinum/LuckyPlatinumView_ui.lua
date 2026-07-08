----------------------------
-- Author: Elex
-- Date: 2021-03-16 Tuesday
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
local LuckyPlatinumView_ui = class("LuckyPlatinumView_ui")

--#ui propertys


--#function
function LuckyPlatinumView_ui:create(owner, viewType, paramTable)
	local ret = LuckyPlatinumView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("LuckyPlatinumView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function LuckyPlatinumView_ui:initLang()
	LabelSmoker:setText(self.m_notRefeshTxt, "9461478")
	LabelSmoker:setText(self.m_pLabelTTF20, "52097705")
	LabelSmoker:setText(self.m_lblFreeN, "9711906")
	ButtonSmoker:setText(self.m_moreBtn, "102162")
	MarqueeSmoker:setText(self.m_pMarquee27, "160694")
	MarqueeSmoker:setText(self.m_lblTip3, "52097706")
end

function LuckyPlatinumView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LuckyPlatinumView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function LuckyPlatinumView_ui:onBtnMoreNotice(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnMoreNotice", pSender, event)
end

function LuckyPlatinumView_ui:onControlButton106(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton106", pSender, event)
end

function LuckyPlatinumView_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

function LuckyPlatinumView_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function LuckyPlatinumView_ui:onClickRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRank", pSender, event)
end

function LuckyPlatinumView_ui:onClickNormal(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNormal", pSender, event)
end

function LuckyPlatinumView_ui:onClickSenior(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSenior", pSender, event)
end

return LuckyPlatinumView_ui

