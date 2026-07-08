----------------------------
-- Author: Elex
-- Date: 2020-11-23 Monday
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
local FTLuckDrawView_ui = class("FTLuckDrawView_ui")

--#ui propertys


--#function
function FTLuckDrawView_ui:create(owner, viewType, paramTable)
	local ret = FTLuckDrawView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FTLuckDrawView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTLuckDrawView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF29, "9700201")
	LabelSmoker:setText(self.m_lblPoolTip, "9711905")
	LabelSmoker:setText(self.m_lblAutoBreak, "9712327")
	LabelSmoker:setText(self.m_lblAuction, "6000001")
	LabelSmoker:setText(self.m_lblFreeN, "9711906")
	LabelSmoker:setText(self.m_titleTxt, "9711904")
end

function FTLuckDrawView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTLuckDrawView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTLuckDrawView_ui:onClickMain(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMain", pSender, event)
end

function FTLuckDrawView_ui:onClickInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInfo", pSender, event)
end

function FTLuckDrawView_ui:onClickRewardPool(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRewardPool", pSender, event)
end

function FTLuckDrawView_ui:onClickAutoBreak(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAutoBreak", pSender, event)
end

function FTLuckDrawView_ui:onClickAuction(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAuction", pSender, event)
end

function FTLuckDrawView_ui:onClickBox(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBox", pSender, event)
end

function FTLuckDrawView_ui:onClickBtnNormal(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnNormal", pSender, event)
end

function FTLuckDrawView_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

function FTLuckDrawView_ui:onClickBtnSenior(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSenior", pSender, event)
end

function FTLuckDrawView_ui:onClickBox(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBox", pSender, event)
end

function FTLuckDrawView_ui:onClickFAQ(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFAQ", pSender, event)
end

return FTLuckDrawView_ui

