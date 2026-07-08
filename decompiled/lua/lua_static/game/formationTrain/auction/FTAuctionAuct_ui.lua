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
local FTAuctionAuct_ui = class("FTAuctionAuct_ui")

--#ui propertys


--#function
function FTAuctionAuct_ui:create(owner, viewType, paramTable)
	local ret = FTAuctionAuct_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FTAuctionAuct.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTAuctionAuct_ui:initLang()
	LabelSmoker:setText(self.m_changeTip, "6100016")
	LabelSmoker:setText(self.m_pLabelBtnDone, "6000005")
end

function FTAuctionAuct_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTAuctionAuct_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTAuctionAuct_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function FTAuctionAuct_ui:onClickSelf(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelf", pSender, event)
end

function FTAuctionAuct_ui:onClickAdd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAdd", pSender, event)
end

function FTAuctionAuct_ui:onClickCut(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCut", pSender, event)
end

function FTAuctionAuct_ui:onClickAuct(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAuct", pSender, event)
end

return FTAuctionAuct_ui

