----------------------------
-- Author: Elex
-- Date: 2019-12-12 Thursday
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
local ChristmasWishesStoreBuyTicket_ui = class("ChristmasWishesStoreBuyTicket_ui")

--#ui propertys


--#function
function ChristmasWishesStoreBuyTicket_ui:create(owner, viewType, paramTable)
	local ret = ChristmasWishesStoreBuyTicket_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("ChristmasWishesStoreBuyTicket.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ChristmasWishesStoreBuyTicket_ui:initLang()
end

function ChristmasWishesStoreBuyTicket_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChristmasWishesStoreBuyTicket_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChristmasWishesStoreBuyTicket_ui:onUseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseClick", pSender, event)
end

function ChristmasWishesStoreBuyTicket_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function ChristmasWishesStoreBuyTicket_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function ChristmasWishesStoreBuyTicket_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

return ChristmasWishesStoreBuyTicket_ui

