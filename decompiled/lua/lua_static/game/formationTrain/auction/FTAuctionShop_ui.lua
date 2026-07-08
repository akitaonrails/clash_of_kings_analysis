----------------------------
-- Author: Elex
-- Date: 2020-08-14 Friday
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
local FTAuctionShop_ui = class("FTAuctionShop_ui")

--#ui propertys


--#function
function FTAuctionShop_ui:create(owner, viewType, paramTable)
	local ret = FTAuctionShop_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FTAuctionShop.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTAuctionShop_ui:initLang()
end

function FTAuctionShop_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTAuctionShop_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTAuctionShop_ui:onControlButton2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton2", pSender, event)
end

function FTAuctionShop_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

return FTAuctionShop_ui

