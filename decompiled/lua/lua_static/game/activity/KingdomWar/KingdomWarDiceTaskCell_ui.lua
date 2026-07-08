----------------------------
-- Author: Elex
-- Date: 2019-04-15 Monday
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
local KingdomWarDiceTaskCell_ui = class("KingdomWarDiceTaskCell_ui")

--#ui propertys


--#function
function KingdomWarDiceTaskCell_ui:create(owner, viewType, paramTable)
	local ret = KingdomWarDiceTaskCell_ui.new()
	CustomUtility:LoadUi("KingdomWarDiceTaskCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingdomWarDiceTaskCell_ui:initLang()
end

function KingdomWarDiceTaskCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingdomWarDiceTaskCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingdomWarDiceTaskCell_ui:onCilckGoto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCilckGoto", pSender, event)
end

return KingdomWarDiceTaskCell_ui

