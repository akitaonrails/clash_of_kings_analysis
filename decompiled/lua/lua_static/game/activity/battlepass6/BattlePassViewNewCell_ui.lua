----------------------------
-- Author: Elex
-- Date: 2025-12-01 Monday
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
local BattlePassViewNewCell_ui = class("BattlePassViewNewCell_ui")

--#ui propertys


--#function
function BattlePassViewNewCell_ui:create(owner, viewType, paramTable)
	local ret = BattlePassViewNewCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("BattlePassViewNewCell.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BattlePassViewNewCell_ui:initLang()
end

function BattlePassViewNewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BattlePassViewNewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BattlePassViewNewCell_ui:onOrdinaryClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOrdinaryClicked", pSender, event)
end

function BattlePassViewNewCell_ui:onEliteClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onEliteClicked", pSender, event)
end

function BattlePassViewNewCell_ui:onUnlockEliteClicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUnlockEliteClicked", pSender, event)
end

function BattlePassViewNewCell_ui:onKing1Clicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onKing1Clicked", pSender, event)
end

function BattlePassViewNewCell_ui:onUnlockKing1Clicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUnlockKing1Clicked", pSender, event)
end

function BattlePassViewNewCell_ui:onKing2Clicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onKing2Clicked", pSender, event)
end

function BattlePassViewNewCell_ui:onUnlockKing2Clicked(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUnlockKing2Clicked", pSender, event)
end

return BattlePassViewNewCell_ui

