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
local FTAuctionView_ui = class("FTAuctionView_ui")

--#ui propertys


--#function
function FTAuctionView_ui:create(owner, viewType, paramTable)
	local ret = FTAuctionView_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:LoadUi("FTAuctionView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTAuctionView_ui:initLang()
end

function FTAuctionView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTAuctionView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTAuctionView_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

function FTAuctionView_ui:onClickMails(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMails", pSender, event)
end

function FTAuctionView_ui:onSwitch1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSwitch1Click", pSender, event)
end

function FTAuctionView_ui:onSwitch2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSwitch2Click", pSender, event)
end

function FTAuctionView_ui:onSwitch3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSwitch3Click", pSender, event)
end

return FTAuctionView_ui

