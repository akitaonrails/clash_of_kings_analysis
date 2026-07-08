----------------------------
-- Author: Elex
-- Date: 2020-09-07 Monday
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
local FTAuctionPutOnItemInfo_ui = class("FTAuctionPutOnItemInfo_ui")

--#ui propertys


--#function
function FTAuctionPutOnItemInfo_ui:create(owner, viewType, paramTable)
	local ret = FTAuctionPutOnItemInfo_ui.new()
	CustomUtility:LoadUi("FTAuctionPutOnItemInfo.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTAuctionPutOnItemInfo_ui:initLang()
	LabelSmoker:setText(self.m_pLabelT4, "6000046")
	LabelSmoker:setText(self.m_lblRate, "6000047")
	LabelSmoker:setText(self.m_pLabelM1, "6000006")
	LabelSmoker:setText(self.m_pLabelM2, "6000069")
	LabelSmoker:setText(self.m_pLabelM3, "6000048")
	LabelSmoker:setText(self.m_pLabelM4, "6000050")
	ButtonSmoker:setText(self.m_btnPutOn, "6000042")
	MarqueeSmoker:setText(self.m_pLabelT1, "6000043")
	MarqueeSmoker:setText(self.m_pLabelT2, "6000107")
	MarqueeSmoker:setText(self.m_pLabelT3, "6000108")
	MarqueeSmoker:setText(self.m_pLabelV1, "6000104")
	MarqueeSmoker:setText(self.m_pLabelV2, "6000103")
end

function FTAuctionPutOnItemInfo_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTAuctionPutOnItemInfo_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTAuctionPutOnItemInfo_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function FTAuctionPutOnItemInfo_ui:onClickPutCut(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPutCut", pSender, event)
end

function FTAuctionPutOnItemInfo_ui:onClickPutAdd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPutAdd", pSender, event)
end

function FTAuctionPutOnItemInfo_ui:onClickAddBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAddBuy", pSender, event)
end

function FTAuctionPutOnItemInfo_ui:onClickCutBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCutBuy", pSender, event)
end

function FTAuctionPutOnItemInfo_ui:onClickAddAuct(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAddAuct", pSender, event)
end

function FTAuctionPutOnItemInfo_ui:onClickCutAuct(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCutAuct", pSender, event)
end

function FTAuctionPutOnItemInfo_ui:onClickTime(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTime", pSender, event)
end

function FTAuctionPutOnItemInfo_ui:onClickTime(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTime", pSender, event)
end

function FTAuctionPutOnItemInfo_ui:onClickTime(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTime", pSender, event)
end

function FTAuctionPutOnItemInfo_ui:onClickTime(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTime", pSender, event)
end

function FTAuctionPutOnItemInfo_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

function FTAuctionPutOnItemInfo_ui:onClickPutOn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPutOn", pSender, event)
end

return FTAuctionPutOnItemInfo_ui

