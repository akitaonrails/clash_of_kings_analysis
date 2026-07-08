----------------------------
-- Author: Elex
-- Date: 2020-08-17 Monday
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
local FTAuctionPriceRecord_ui = class("FTAuctionPriceRecord_ui")

--#ui propertys


--#function
function FTAuctionPriceRecord_ui:create(owner, viewType, paramTable)
	local ret = FTAuctionPriceRecord_ui.new()
	CustomUtility:LoadUi("FTAuctionPriceRecord.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTAuctionPriceRecord_ui:initLang()
end

function FTAuctionPriceRecord_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTAuctionPriceRecord_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTAuctionPriceRecord_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

return FTAuctionPriceRecord_ui

