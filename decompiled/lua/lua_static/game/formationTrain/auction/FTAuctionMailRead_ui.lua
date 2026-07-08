----------------------------
-- Author: Elex
-- Date: 2020-12-21 Monday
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
local FTAuctionMailRead_ui = class("FTAuctionMailRead_ui")

--#ui propertys


--#function
function FTAuctionMailRead_ui:create(owner, viewType, paramTable)
	local ret = FTAuctionMailRead_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("FTAuctionMailRead.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTAuctionMailRead_ui:initLang()
	ButtonSmoker:setText(self.m_btnReward, "105572")
end

function FTAuctionMailRead_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTAuctionMailRead_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTAuctionMailRead_ui:onReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnClick", pSender, event)
end

function FTAuctionMailRead_ui:onClickReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReward", pSender, event)
end

function FTAuctionMailRead_ui:onDeleteClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDeleteClick", pSender, event)
end

function FTAuctionMailRead_ui:onAddSaveClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddSaveClick", pSender, event)
end

function FTAuctionMailRead_ui:onClickBtnLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnLeft", pSender, event)
end

function FTAuctionMailRead_ui:onClickBtnRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRight", pSender, event)
end

return FTAuctionMailRead_ui

