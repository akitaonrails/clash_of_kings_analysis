----------------------------
-- Author: Elex
-- Date: 2019-10-16 Wednesday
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
local TreasureMapActTreasureCell_ui = class("TreasureMapActTreasureCell_ui")

--#ui propertys


--#function
function TreasureMapActTreasureCell_ui:create(owner, viewType, paramTable)
	local ret = TreasureMapActTreasureCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(306, true)
	CustomUtility:LoadUi("TreasureMapActTreasureCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TreasureMapActTreasureCell_ui:initLang()
end

function TreasureMapActTreasureCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TreasureMapActTreasureCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TreasureMapActTreasureCell_ui:onClickSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelect", pSender, event)
end

function TreasureMapActTreasureCell_ui:onClickUpgrade(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUpgrade", pSender, event)
end

function TreasureMapActTreasureCell_ui:onClickSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelect", pSender, event)
end

function TreasureMapActTreasureCell_ui:onClickUpgrade(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUpgrade", pSender, event)
end

function TreasureMapActTreasureCell_ui:onClickSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelect", pSender, event)
end

function TreasureMapActTreasureCell_ui:onClickUpgrade(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUpgrade", pSender, event)
end

return TreasureMapActTreasureCell_ui

