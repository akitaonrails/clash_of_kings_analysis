----------------------------
-- Author: Elex
-- Date: 2020-07-06 Monday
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
local FTAuctionOwnRecord_ui = class("FTAuctionOwnRecord_ui")

--#ui propertys


--#function
function FTAuctionOwnRecord_ui:create(owner, viewType, paramTable)
	local ret = FTAuctionOwnRecord_ui.new()
	CustomUtility:LoadUi("FTAuctionOwnRecord.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTAuctionOwnRecord_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "101528")
end

function FTAuctionOwnRecord_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTAuctionOwnRecord_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTAuctionOwnRecord_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

return FTAuctionOwnRecord_ui

