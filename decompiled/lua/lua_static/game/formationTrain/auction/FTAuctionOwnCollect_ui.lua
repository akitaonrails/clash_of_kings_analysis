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
local FTAuctionOwnCollect_ui = class("FTAuctionOwnCollect_ui")

--#ui propertys


--#function
function FTAuctionOwnCollect_ui:create(owner, viewType, paramTable)
	local ret = FTAuctionOwnCollect_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FTAuctionOwnCollect.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTAuctionOwnCollect_ui:initLang()
end

function FTAuctionOwnCollect_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTAuctionOwnCollect_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTAuctionOwnCollect_ui:onClickRecord(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRecord", pSender, event)
end

return FTAuctionOwnCollect_ui

