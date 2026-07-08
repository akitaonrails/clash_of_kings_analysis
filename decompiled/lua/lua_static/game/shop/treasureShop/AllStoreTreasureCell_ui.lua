----------------------------
-- Author: Elex
-- Date: 2018-12-13 Thursday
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
local AllStoreTreasureCell_ui = class("AllStoreTreasureCell_ui")

--#ui propertys


--#function
function AllStoreTreasureCell_ui:create(owner, viewType, paramTable)
	local ret = AllStoreTreasureCell_ui.new()
	CustomUtility:DoRes(102, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("AllStoreTreasureCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllStoreTreasureCell_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF2, "102164")
	LabelSmoker:setText(self.m_lblSuper, "104933")
end

function AllStoreTreasureCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllStoreTreasureCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllStoreTreasureCell_ui:onBuyButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButtonClick", pSender, event)
end

return AllStoreTreasureCell_ui

