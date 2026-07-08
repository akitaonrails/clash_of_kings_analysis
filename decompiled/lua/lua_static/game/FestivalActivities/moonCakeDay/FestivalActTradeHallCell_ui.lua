----------------------------
-- Author: Elex
-- Date: 2019-09-03 Tuesday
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
local FestivalActTradeHallCell_ui = class("FestivalActTradeHallCell_ui")

--#ui propertys


--#function
function FestivalActTradeHallCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalActTradeHallCell_ui.new()
	CustomUtility:LoadUi("FestivalActTradeHallCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActTradeHallCell_ui:initLang()
	ButtonSmoker:setText(self.m_btnTrade, "102280")
end

function FestivalActTradeHallCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActTradeHallCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActTradeHallCell_ui:onClickTradeBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTradeBtn", pSender, event)
end

return FestivalActTradeHallCell_ui

