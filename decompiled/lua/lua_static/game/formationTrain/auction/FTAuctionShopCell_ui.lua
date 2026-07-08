----------------------------
-- Author: Elex
-- Date: 2020-08-07 Friday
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
local FTAuctionShopCell_ui = class("FTAuctionShopCell_ui")

--#ui propertys


--#function
function FTAuctionShopCell_ui:create(owner, viewType, paramTable)
	local ret = FTAuctionShopCell_ui.new()
	CustomUtility:DoRes(305, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("FTAuctionShopCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTAuctionShopCell_ui:initLang()
end

function FTAuctionShopCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTAuctionShopCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTAuctionShopCell_ui:onBuyButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButtonClick", pSender, event)
end

return FTAuctionShopCell_ui

