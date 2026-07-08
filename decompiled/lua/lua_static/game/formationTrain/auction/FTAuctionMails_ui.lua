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
local FTAuctionMails_ui = class("FTAuctionMails_ui")

--#ui propertys


--#function
function FTAuctionMails_ui:create(owner, viewType, paramTable)
	local ret = FTAuctionMails_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("FTAuctionMails.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTAuctionMails_ui:initLang()
	LabelSmoker:setText(self.m_noMail, "105385")
	ButtonSmoker:setText(self.m_pBtnQuickReceive, "175207")
end

function FTAuctionMails_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTAuctionMails_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTAuctionMails_ui:onQuickReceive(pSender, event)
	ButtonSmoker:forwardFunction(self, "onQuickReceive", pSender, event)
end

function FTAuctionMails_ui:onClickDelete(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDelete", pSender, event)
end

return FTAuctionMails_ui

