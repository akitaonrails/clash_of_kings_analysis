----------------------------
-- Author: Elex
-- Date: 2020-02-20 Thursday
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
local GoldDigTreasureTaskCell_ui = class("GoldDigTreasureTaskCell_ui")

--#ui propertys


--#function
function GoldDigTreasureTaskCell_ui:create(owner, viewType, paramTable)
	local ret = GoldDigTreasureTaskCell_ui.new()
	CustomUtility:LoadUi("GoldDigTreasureTaskCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function GoldDigTreasureTaskCell_ui:initLang()
end

function GoldDigTreasureTaskCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function GoldDigTreasureTaskCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function GoldDigTreasureTaskCell_ui:onGetButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetButtonClick", pSender, event)
end

function GoldDigTreasureTaskCell_ui:onGotoButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGotoButtonClick", pSender, event)
end

return GoldDigTreasureTaskCell_ui

