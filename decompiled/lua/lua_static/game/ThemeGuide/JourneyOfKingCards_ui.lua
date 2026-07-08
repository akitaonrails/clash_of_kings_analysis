----------------------------
-- Author: Elex
-- Date: 2022-09-16 Friday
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
local JourneyOfKingCards_ui = class("JourneyOfKingCards_ui")

--#ui propertys


--#function
function JourneyOfKingCards_ui:create(owner, viewType, paramTable)
	local ret = JourneyOfKingCards_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("JourneyOfKingCards.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function JourneyOfKingCards_ui:initLang()
end

function JourneyOfKingCards_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function JourneyOfKingCards_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function JourneyOfKingCards_ui:onClickCollectBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCollectBtn", pSender, event)
end

function JourneyOfKingCards_ui:onClickBtnTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTip", pSender, event)
end

function JourneyOfKingCards_ui:onClickBtnReplay(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnReplay", pSender, event)
end

function JourneyOfKingCards_ui:onBtnRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRight", pSender, event)
end

function JourneyOfKingCards_ui:onBtnLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnLeft", pSender, event)
end

return JourneyOfKingCards_ui

