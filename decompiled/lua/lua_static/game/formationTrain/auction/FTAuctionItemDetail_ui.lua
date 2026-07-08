----------------------------
-- Author: Elex
-- Date: 2020-08-26 Wednesday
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
local FTAuctionItemDetail_ui = class("FTAuctionItemDetail_ui")

--#ui propertys


--#function
function FTAuctionItemDetail_ui:create(owner, viewType, paramTable)
	local ret = FTAuctionItemDetail_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:LoadUi("FTAuctionItemDetail.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTAuctionItemDetail_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "101528")
end

function FTAuctionItemDetail_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTAuctionItemDetail_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTAuctionItemDetail_ui:onClickOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOK", pSender, event)
end

function FTAuctionItemDetail_ui:onClickCancel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCancel", pSender, event)
end

function FTAuctionItemDetail_ui:onClickAuction(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAuction", pSender, event)
end

function FTAuctionItemDetail_ui:onClickBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuy", pSender, event)
end

function FTAuctionItemDetail_ui:onClickRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRight", pSender, event)
end

function FTAuctionItemDetail_ui:onClickLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeft", pSender, event)
end

return FTAuctionItemDetail_ui

