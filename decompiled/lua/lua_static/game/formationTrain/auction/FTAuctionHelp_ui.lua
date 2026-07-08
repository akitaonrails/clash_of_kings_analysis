----------------------------
-- Author: Elex
-- Date: 2021-01-04 Monday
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
local FTAuctionHelp_ui = class("FTAuctionHelp_ui")

--#ui propertys


--#function
function FTAuctionHelp_ui:create(owner, viewType, paramTable)
	local ret = FTAuctionHelp_ui.new()
	CustomUtility:LoadUi("FTAuctionHelp.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTAuctionHelp_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "101528")
	LabelSmoker:setText(self.m_lblFilter, "6100022")
	LabelSmoker:setText(self.m_lblSearch, "6100023")
	LabelSmoker:setText(self.m_lblTitleSuit, "9711873")
	LabelSmoker:setText(self.m_lblAutoDesc, "52082005")
	LabelSmoker:setText(self.m_pLabelM1Auct, "52082003")
	LabelSmoker:setText(self.m_pLabelM1, "6100025")
	LabelSmoker:setText(self.m_pLabelM2, "6100026")
	ButtonSmoker:setText(self.m_btnClear, "132247")
	ButtonSmoker:setText(self.m_btnOK, "confirm")
	ButtonSmoker:setText(self.m_btnBuyCard, "6100029")
	ButtonSmoker:setText(self.m_btnSearch, "6100030")
	MarqueeSmoker:setText(self.m_currCoinDesc, "6100027")
	MarqueeSmoker:setText(self.m_needCoinDesc, "6100028")
end

function FTAuctionHelp_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTAuctionHelp_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTAuctionHelp_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function FTAuctionHelp_ui:onSwitch1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSwitch1Click", pSender, event)
end

function FTAuctionHelp_ui:onSwitch2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSwitch2Click", pSender, event)
end

function FTAuctionHelp_ui:onClickClear(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClear", pSender, event)
end

function FTAuctionHelp_ui:onClickOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOK", pSender, event)
end

function FTAuctionHelp_ui:onClickCheck(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCheck", pSender, event)
end

function FTAuctionHelp_ui:onClickAddPriceAuct(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAddPriceAuct", pSender, event)
end

function FTAuctionHelp_ui:onClickCutPriceAuct(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCutPriceAuct", pSender, event)
end

function FTAuctionHelp_ui:onClickCheck(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCheck", pSender, event)
end

function FTAuctionHelp_ui:onClickAddPrice(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAddPrice", pSender, event)
end

function FTAuctionHelp_ui:onClickCutPrice(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCutPrice", pSender, event)
end

function FTAuctionHelp_ui:onClickNumCut(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNumCut", pSender, event)
end

function FTAuctionHelp_ui:onClickNumAdd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickNumAdd", pSender, event)
end

function FTAuctionHelp_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

function FTAuctionHelp_ui:onClickBuyCard(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuyCard", pSender, event)
end

function FTAuctionHelp_ui:onClickSearch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSearch", pSender, event)
end

return FTAuctionHelp_ui

