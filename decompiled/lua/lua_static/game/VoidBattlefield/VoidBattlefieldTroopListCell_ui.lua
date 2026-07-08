----------------------------
-- Author: Elex
-- Date: 2019-02-27 Wednesday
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
local VoidBattlefieldTroopListCell_ui = class("VoidBattlefieldTroopListCell_ui")

--#ui propertys


--#function
function VoidBattlefieldTroopListCell_ui:create(owner, viewType, paramTable)
	local ret = VoidBattlefieldTroopListCell_ui.new()
	CustomUtility:LoadUi("VoidBattlefieldTroopListCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function VoidBattlefieldTroopListCell_ui:initLang()
end

function VoidBattlefieldTroopListCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function VoidBattlefieldTroopListCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function VoidBattlefieldTroopListCell_ui:onClickTroopDetail(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTroopDetail", pSender, event)
end

function VoidBattlefieldTroopListCell_ui:onClickTroopCallBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTroopCallBack", pSender, event)
end

function VoidBattlefieldTroopListCell_ui:onClickTroopAttack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTroopAttack", pSender, event)
end

function VoidBattlefieldTroopListCell_ui:onClickTroopAggregation(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTroopAggregation", pSender, event)
end

function VoidBattlefieldTroopListCell_ui:onClickTroopAttack2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTroopAttack2", pSender, event)
end

return VoidBattlefieldTroopListCell_ui

