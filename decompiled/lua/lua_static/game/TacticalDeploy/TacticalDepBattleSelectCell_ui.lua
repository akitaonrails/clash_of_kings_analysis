----------------------------
-- Author: Elex
-- Date: 2019-02-19 Tuesday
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
local TacticalDepBattleSelectCell_ui = class("TacticalDepBattleSelectCell_ui")

--#ui propertys


--#function
function TacticalDepBattleSelectCell_ui:create(owner, viewType, paramTable)
	local ret = TacticalDepBattleSelectCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TacticalDepBattleSelectCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TacticalDepBattleSelectCell_ui:initLang()
end

function TacticalDepBattleSelectCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TacticalDepBattleSelectCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TacticalDepBattleSelectCell_ui:onClickSpr1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSpr1", pSender, event)
end

function TacticalDepBattleSelectCell_ui:onClickSpr2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSpr2", pSender, event)
end

function TacticalDepBattleSelectCell_ui:onClickSpr3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSpr3", pSender, event)
end

function TacticalDepBattleSelectCell_ui:onClickSpr4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSpr4", pSender, event)
end

return TacticalDepBattleSelectCell_ui

