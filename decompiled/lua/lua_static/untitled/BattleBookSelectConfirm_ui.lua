----------------------------
-- Author: Elex
-- Date: 2025-09-26 Friday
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
local BattleBookSelectConfirm_ui = class("BattleBookSelectConfirm_ui")

--#ui propertys


--#function
function BattleBookSelectConfirm_ui:create(owner, viewType, paramTable)
	local ret = BattleBookSelectConfirm_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("BattleBookSelectConfirm.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BattleBookSelectConfirm_ui:initLang()
end

function BattleBookSelectConfirm_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BattleBookSelectConfirm_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BattleBookSelectConfirm_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function BattleBookSelectConfirm_ui:onUseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseClick", pSender, event)
end

return BattleBookSelectConfirm_ui

