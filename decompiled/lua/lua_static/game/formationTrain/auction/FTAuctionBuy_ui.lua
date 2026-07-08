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
local FTAuctionBuy_ui = class("FTAuctionBuy_ui")

--#ui propertys


--#function
function FTAuctionBuy_ui:create(owner, viewType, paramTable)
	local ret = FTAuctionBuy_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FTAuctionBuy.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTAuctionBuy_ui:initLang()
	LabelSmoker:setText(self.m_pLabelBtnDone, "102148")
end

function FTAuctionBuy_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTAuctionBuy_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTAuctionBuy_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function FTAuctionBuy_ui:onClickSelf(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelf", pSender, event)
end

function FTAuctionBuy_ui:onClickBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuy", pSender, event)
end

return FTAuctionBuy_ui

