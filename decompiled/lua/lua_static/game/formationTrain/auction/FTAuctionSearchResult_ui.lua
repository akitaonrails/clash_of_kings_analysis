----------------------------
-- Author: Elex
-- Date: 2020-12-28 Monday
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
local FTAuctionSearchResult_ui = class("FTAuctionSearchResult_ui")

--#ui propertys


--#function
function FTAuctionSearchResult_ui:create(owner, viewType, paramTable)
	local ret = FTAuctionSearchResult_ui.new()
	CustomUtility:LoadUi("FTAuctionSearchResult.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTAuctionSearchResult_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "6100023")
	LabelSmoker:setText(self.m_lblTips, "6100031")
	LabelSmoker:setText(self.m_lblNone, "6100035")
	ButtonSmoker:setText(self.m_btnStop, "6100034")
	ButtonSmoker:setText(self.m_btnOK, "190015")
end

function FTAuctionSearchResult_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTAuctionSearchResult_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTAuctionSearchResult_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function FTAuctionSearchResult_ui:onClickStop(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickStop", pSender, event)
end

function FTAuctionSearchResult_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

return FTAuctionSearchResult_ui

