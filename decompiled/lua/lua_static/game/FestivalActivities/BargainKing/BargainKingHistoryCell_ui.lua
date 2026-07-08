----------------------------
-- Author: Elex
-- Date: 2021-07-30 Friday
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
local BargainKingHistoryCell_ui = class("BargainKingHistoryCell_ui")

--#ui propertys


--#function
function BargainKingHistoryCell_ui:create(owner, viewType, paramTable)
	local ret = BargainKingHistoryCell_ui.new()
	CustomUtility:LoadUi("BargainKingHistoryCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BargainKingHistoryCell_ui:initLang()
end

function BargainKingHistoryCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BargainKingHistoryCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return BargainKingHistoryCell_ui

