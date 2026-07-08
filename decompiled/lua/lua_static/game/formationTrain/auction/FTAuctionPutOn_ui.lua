----------------------------
-- Author: Elex
-- Date: 2020-09-14 Monday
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
local FTAuctionPutOn_ui = class("FTAuctionPutOn_ui")

--#ui propertys


--#function
function FTAuctionPutOn_ui:create(owner, viewType, paramTable)
	local ret = FTAuctionPutOn_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FTAuctionPutOn.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTAuctionPutOn_ui:initLang()
	LabelSmoker:setText(self.m_lblSelect, "115014")
	LabelSmoker:setText(self.m_pLabelTTF3, "101731")
end

function FTAuctionPutOn_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTAuctionPutOn_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTAuctionPutOn_ui:onClickSelf(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelf", pSender, event)
end

function FTAuctionPutOn_ui:onClickFilter(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFilter", pSender, event)
end

function FTAuctionPutOn_ui:onClickSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelect", pSender, event)
end

function FTAuctionPutOn_ui:onTabClick1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick1", pSender, event)
end

function FTAuctionPutOn_ui:onTabClick2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick2", pSender, event)
end

return FTAuctionPutOn_ui

