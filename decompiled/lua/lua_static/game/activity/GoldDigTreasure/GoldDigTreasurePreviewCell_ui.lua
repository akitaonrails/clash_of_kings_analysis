----------------------------
-- Author: Elex
-- Date: 2020-02-12 Wednesday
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
local GoldDigTreasurePreviewCell_ui = class("GoldDigTreasurePreviewCell_ui")

--#ui propertys


--#function
function GoldDigTreasurePreviewCell_ui:create(owner, viewType, paramTable)
	local ret = GoldDigTreasurePreviewCell_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("GoldDigTreasurePreviewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GoldDigTreasurePreviewCell_ui:initLang()
end

function GoldDigTreasurePreviewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GoldDigTreasurePreviewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return GoldDigTreasurePreviewCell_ui

