----------------------------
-- Author: Elex
-- Date: 2020-07-07 Tuesday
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
local FTAuctionDetail_ui = class("FTAuctionDetail_ui")

--#ui propertys


--#function
function FTAuctionDetail_ui:create(owner, viewType, paramTable)
	local ret = FTAuctionDetail_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FTAuctionDetail.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTAuctionDetail_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "101528")
end

function FTAuctionDetail_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTAuctionDetail_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTAuctionDetail_ui:onClickLock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLock", pSender, event)
end

function FTAuctionDetail_ui:onClickDetail(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetail", pSender, event)
end

function FTAuctionDetail_ui:onClickOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOK", pSender, event)
end

function FTAuctionDetail_ui:onClickCancel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCancel", pSender, event)
end

function FTAuctionDetail_ui:onClickAuction(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAuction", pSender, event)
end

function FTAuctionDetail_ui:onClickBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuy", pSender, event)
end

function FTAuctionDetail_ui:onClickRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRight", pSender, event)
end

function FTAuctionDetail_ui:onClickLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeft", pSender, event)
end

return FTAuctionDetail_ui

