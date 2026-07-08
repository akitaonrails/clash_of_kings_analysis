----------------------------
-- Author: Elex
-- Date: 2025-05-12 Monday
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
local HolylandFTBattleSelectCell_ui = class("HolylandFTBattleSelectCell_ui")

--#ui propertys


--#function
function HolylandFTBattleSelectCell_ui:create(owner, viewType, paramTable)
	local ret = HolylandFTBattleSelectCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("HolylandFTBattleSelectCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HolylandFTBattleSelectCell_ui:initLang()
end

function HolylandFTBattleSelectCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HolylandFTBattleSelectCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HolylandFTBattleSelectCell_ui:onClickSpr1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSpr1", pSender, event)
end

function HolylandFTBattleSelectCell_ui:onClickSpr2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSpr2", pSender, event)
end

function HolylandFTBattleSelectCell_ui:onClickSpr3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSpr3", pSender, event)
end

function HolylandFTBattleSelectCell_ui:onClickSpr4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSpr4", pSender, event)
end

return HolylandFTBattleSelectCell_ui

