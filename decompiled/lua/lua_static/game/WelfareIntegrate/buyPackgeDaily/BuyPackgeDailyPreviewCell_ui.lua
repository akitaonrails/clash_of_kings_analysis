----------------------------
-- Author: Elex
-- Date: 2019-11-27 Wednesday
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
local BuyPackgeDailyPreviewCell_ui = class("BuyPackgeDailyPreviewCell_ui")

--#ui propertys


--#function
function BuyPackgeDailyPreviewCell_ui:create(owner, viewType, paramTable)
	local ret = BuyPackgeDailyPreviewCell_ui.new()
	CustomUtility:LoadUi("GoldDigTreasurePreviewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function BuyPackgeDailyPreviewCell_ui:initLang()
end

function BuyPackgeDailyPreviewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BuyPackgeDailyPreviewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return BuyPackgeDailyPreviewCell_ui

