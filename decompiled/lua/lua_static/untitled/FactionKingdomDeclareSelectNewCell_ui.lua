----------------------------
-- Author: Elex
-- Date: 2023-08-22 Tuesday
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
local FactionKingdomDeclareSelectNewCell_ui = class("FactionKingdomDeclareSelectNewCell_ui")

--#ui propertys


--#function
function FactionKingdomDeclareSelectNewCell_ui:create(owner, viewType, paramTable)
	local ret = FactionKingdomDeclareSelectNewCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FactionKingdomDeclareSelectNewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FactionKingdomDeclareSelectNewCell_ui:initLang()
end

function FactionKingdomDeclareSelectNewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FactionKingdomDeclareSelectNewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FactionKingdomDeclareSelectNewCell_ui:onClickSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelect", pSender, event)
end

return FactionKingdomDeclareSelectNewCell_ui

