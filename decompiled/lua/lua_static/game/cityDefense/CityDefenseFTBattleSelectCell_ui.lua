----------------------------
-- Author: Elex
-- Date: 2023-06-20 Tuesday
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
local CityDefenseFTBattleSelectCell_ui = class("CityDefenseFTBattleSelectCell_ui")

--#ui propertys


--#function
function CityDefenseFTBattleSelectCell_ui:create(owner, viewType, paramTable)
	local ret = CityDefenseFTBattleSelectCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("CityDefenseFTBattleSelectCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CityDefenseFTBattleSelectCell_ui:initLang()
end

function CityDefenseFTBattleSelectCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CityDefenseFTBattleSelectCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CityDefenseFTBattleSelectCell_ui:onClickSpr1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSpr1", pSender, event)
end

function CityDefenseFTBattleSelectCell_ui:onClickSpr2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSpr2", pSender, event)
end

function CityDefenseFTBattleSelectCell_ui:onClickSpr3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSpr3", pSender, event)
end

function CityDefenseFTBattleSelectCell_ui:onClickSpr4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSpr4", pSender, event)
end

return CityDefenseFTBattleSelectCell_ui

