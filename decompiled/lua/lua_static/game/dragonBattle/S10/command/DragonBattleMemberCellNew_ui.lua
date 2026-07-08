----------------------------
-- Author: Elex
-- Date: 2023-10-23 Monday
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
local DragonBattleMemberCellNew_ui = class("DragonBattleMemberCellNew_ui")

--#ui propertys


--#function
function DragonBattleMemberCellNew_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleMemberCellNew_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleMemberCellNew.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBattleMemberCellNew_ui:initLang()
end

function DragonBattleMemberCellNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleMemberCellNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleMemberCellNew_ui:onClickChooseBattle(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChooseBattle", pSender, event)
end

function DragonBattleMemberCellNew_ui:onClickCancelBattle(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCancelBattle", pSender, event)
end

return DragonBattleMemberCellNew_ui

