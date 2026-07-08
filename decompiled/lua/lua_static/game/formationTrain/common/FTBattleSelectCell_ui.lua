----------------------------
-- Author: Elex
-- Date: 2020-02-28 Friday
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
local FTBattleSelectCell_ui = class("FTBattleSelectCell_ui")

--#ui propertys


--#function
function FTBattleSelectCell_ui:create(owner, viewType, paramTable)
	local ret = FTBattleSelectCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FTBattleSelectCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTBattleSelectCell_ui:initLang()
end

function FTBattleSelectCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTBattleSelectCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTBattleSelectCell_ui:onClickSpr1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSpr1", pSender, event)
end

function FTBattleSelectCell_ui:onClickSpr2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSpr2", pSender, event)
end

function FTBattleSelectCell_ui:onClickSpr3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSpr3", pSender, event)
end

function FTBattleSelectCell_ui:onClickSpr4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSpr4", pSender, event)
end

return FTBattleSelectCell_ui

