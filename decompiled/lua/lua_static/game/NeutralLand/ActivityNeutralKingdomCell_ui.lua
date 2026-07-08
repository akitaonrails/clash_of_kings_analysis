----------------------------
-- Author: Elex
-- Date: 2020-03-10 Tuesday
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
local ActivityNeutralKingdomCell_ui = class("ActivityNeutralKingdomCell_ui")

--#ui propertys


--#function
function ActivityNeutralKingdomCell_ui:create(owner, viewType, paramTable)
	local ret = ActivityNeutralKingdomCell_ui.new()
	CustomUtility:DoRes(513, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("ActivityNeutralKingdomCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActivityNeutralKingdomCell_ui:initLang()
end

function ActivityNeutralKingdomCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityNeutralKingdomCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActivityNeutralKingdomCell_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function ActivityNeutralKingdomCell_ui:onClickSetTime(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSetTime", pSender, event)
end

return ActivityNeutralKingdomCell_ui

