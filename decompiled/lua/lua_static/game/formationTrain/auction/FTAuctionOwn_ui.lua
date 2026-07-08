----------------------------
-- Author: Elex
-- Date: 2020-09-07 Monday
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
local FTAuctionOwn_ui = class("FTAuctionOwn_ui")

--#ui propertys


--#function
function FTAuctionOwn_ui:create(owner, viewType, paramTable)
	local ret = FTAuctionOwn_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FTAuctionOwn.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTAuctionOwn_ui:initLang()
end

function FTAuctionOwn_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTAuctionOwn_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTAuctionOwn_ui:onTabClick1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick1", pSender, event)
end

function FTAuctionOwn_ui:onTabClick2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick2", pSender, event)
end

return FTAuctionOwn_ui

