----------------------------
-- Author: Elex
-- Date: 2019-03-04 Monday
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
local VoidBattlefieldKingdomListCell_ui = class("VoidBattlefieldKingdomListCell_ui")

--#ui propertys


--#function
function VoidBattlefieldKingdomListCell_ui:create(owner, viewType, paramTable)
	local ret = VoidBattlefieldKingdomListCell_ui.new()
	CustomUtility:LoadUi("VoidBattlefieldKingdomListCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function VoidBattlefieldKingdomListCell_ui:initLang()
end

function VoidBattlefieldKingdomListCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function VoidBattlefieldKingdomListCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function VoidBattlefieldKingdomListCell_ui:onBtnAttackClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnAttackClick", pSender, event)
end

return VoidBattlefieldKingdomListCell_ui

