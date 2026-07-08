----------------------------
-- Author: Elex
-- Date: 2019-04-11 Thursday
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
local KingdomWarDiceGiveCell_ui = class("KingdomWarDiceGiveCell_ui")

--#ui propertys


--#function
function KingdomWarDiceGiveCell_ui:create(owner, viewType, paramTable)
	local ret = KingdomWarDiceGiveCell_ui.new()
	CustomUtility:LoadUi("KingdomWarDiceGiveCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingdomWarDiceGiveCell_ui:initLang()
	ButtonSmoker:setText(self.m_btn, "550109")
end

function KingdomWarDiceGiveCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingdomWarDiceGiveCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingdomWarDiceGiveCell_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

return KingdomWarDiceGiveCell_ui

