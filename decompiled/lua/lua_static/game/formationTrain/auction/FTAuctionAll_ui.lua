----------------------------
-- Author: Elex
-- Date: 2025-03-10 Monday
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
local FTAuctionAll_ui = class("FTAuctionAll_ui")

--#ui propertys


--#function
function FTAuctionAll_ui:create(owner, viewType, paramTable)
	local ret = FTAuctionAll_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FTAuctionAll.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTAuctionAll_ui:initLang()
	LabelSmoker:setText(self.m_lblEmpty, "6000099")
	LabelSmoker:setText(self.m_lblSelect, "6100036")
	LabelSmoker:setText(self.m_pLabelTTF3, "9900334")
	LabelSmoker:setText(self.m_pLabelTTF29, "9711904")
end

function FTAuctionAll_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTAuctionAll_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTAuctionAll_ui:onTabClick1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick1", pSender, event)
end

function FTAuctionAll_ui:onTabClick2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick2", pSender, event)
end

function FTAuctionAll_ui:onClickFilter(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFilter", pSender, event)
end

function FTAuctionAll_ui:onClickRefresh(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRefresh", pSender, event)
end

function FTAuctionAll_ui:onClickFTLuck(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFTLuck", pSender, event)
end

return FTAuctionAll_ui

