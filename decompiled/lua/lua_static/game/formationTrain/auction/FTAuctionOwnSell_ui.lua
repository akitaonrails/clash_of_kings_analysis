----------------------------
-- Author: Elex
-- Date: 2020-09-01 Tuesday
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
local FTAuctionOwnSell_ui = class("FTAuctionOwnSell_ui")

--#ui propertys


--#function
function FTAuctionOwnSell_ui:create(owner, viewType, paramTable)
	local ret = FTAuctionOwnSell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FTAuctionOwnSell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTAuctionOwnSell_ui:initLang()
end

function FTAuctionOwnSell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTAuctionOwnSell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTAuctionOwnSell_ui:onClickRecord(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRecord", pSender, event)
end

return FTAuctionOwnSell_ui

