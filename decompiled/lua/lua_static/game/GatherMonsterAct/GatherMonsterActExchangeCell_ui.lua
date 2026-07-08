----------------------------
-- Author: Elex
-- Date: 2026-05-11 Monday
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
local GatherMonsterActExchangeCell_ui = class("GatherMonsterActExchangeCell_ui")

--#ui propertys


--#function
function GatherMonsterActExchangeCell_ui:create(owner, viewType, paramTable)
	local ret = GatherMonsterActExchangeCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("GatherMonsterActExchangeCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GatherMonsterActExchangeCell_ui:initLang()
	ButtonSmoker:setText(self.m_exchangeBtn, "53142910")
end

function GatherMonsterActExchangeCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GatherMonsterActExchangeCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GatherMonsterActExchangeCell_ui:onClickExchange(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExchange", pSender, event)
end

return GatherMonsterActExchangeCell_ui

