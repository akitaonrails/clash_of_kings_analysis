----------------------------
-- Author: Elex
-- Date: 2020-08-17 Monday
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
local FTAuctionPutOnInfo_ui = class("FTAuctionPutOnInfo_ui")

--#ui propertys


--#function
function FTAuctionPutOnInfo_ui:create(owner, viewType, paramTable)
	local ret = FTAuctionPutOnInfo_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FTAuctionPutOnInfo.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTAuctionPutOnInfo_ui:initLang()
	LabelSmoker:setText(self.m_pLabelT4, "6000046")
	LabelSmoker:setText(self.m_lblRate, "6000047")
	LabelSmoker:setText(self.m_pLabelM1, "6000006")
	LabelSmoker:setText(self.m_pLabelM2, "6000069")
	LabelSmoker:setText(self.m_pLabelM3, "6000048")
	LabelSmoker:setText(self.m_pLabelM4, "6000050")
	ButtonSmoker:setText(self.m_btnPutOn, "6000042")
	MarqueeSmoker:setText(self.m_pLabelT1, "6000043")
	MarqueeSmoker:setText(self.m_pLabelT2, "6000044")
	MarqueeSmoker:setText(self.m_pLabelT3, "6000045")
end

function FTAuctionPutOnInfo_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTAuctionPutOnInfo_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTAuctionPutOnInfo_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function FTAuctionPutOnInfo_ui:onClickSelf(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelf", pSender, event)
end

function FTAuctionPutOnInfo_ui:onClickAddBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAddBuy", pSender, event)
end

function FTAuctionPutOnInfo_ui:onClickCutBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCutBuy", pSender, event)
end

function FTAuctionPutOnInfo_ui:onClickAddAuct(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAddAuct", pSender, event)
end

function FTAuctionPutOnInfo_ui:onClickCutAuct(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCutAuct", pSender, event)
end

function FTAuctionPutOnInfo_ui:onClickTime(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTime", pSender, event)
end

function FTAuctionPutOnInfo_ui:onClickTime(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTime", pSender, event)
end

function FTAuctionPutOnInfo_ui:onClickTime(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTime", pSender, event)
end

function FTAuctionPutOnInfo_ui:onClickTime(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTime", pSender, event)
end

function FTAuctionPutOnInfo_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

function FTAuctionPutOnInfo_ui:onClickPutOn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPutOn", pSender, event)
end

return FTAuctionPutOnInfo_ui

