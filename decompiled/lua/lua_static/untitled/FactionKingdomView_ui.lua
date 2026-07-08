----------------------------
-- Author: Elex
-- Date: 2023-12-28 Thursday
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
local FactionKingdomView_ui = class("FactionKingdomView_ui")

--#ui propertys


--#function
function FactionKingdomView_ui:create(owner, viewType, paramTable)
	local ret = FactionKingdomView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FactionKingdomView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FactionKingdomView_ui:initLang()
end

function FactionKingdomView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FactionKingdomView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FactionKingdomView_ui:onClickBelongNum(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBelongNum", pSender, event)
end

function FactionKingdomView_ui:onClickbuff(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickbuff", pSender, event)
end

function FactionKingdomView_ui:onClickSetSign(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSetSign", pSender, event)
end

function FactionKingdomView_ui:onClickSetMessage(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSetMessage", pSender, event)
end

function FactionKingdomView_ui:onBtnGotoMap(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnGotoMap", pSender, event)
end

function FactionKingdomView_ui:onButtonAdventure(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonAdventure", pSender, event)
end

function FactionKingdomView_ui:onButtonWeature(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonWeature", pSender, event)
end

return FactionKingdomView_ui

