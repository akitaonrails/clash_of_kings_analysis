----------------------------
-- Author: Elex
-- Date: 2025-03-12 Wednesday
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
local SeaTradeRewardCell_ui = class("SeaTradeRewardCell_ui")

--#ui propertys


--#function
function SeaTradeRewardCell_ui:create(owner, viewType, paramTable)
	local ret = SeaTradeRewardCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SeaTradeRewardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SeaTradeRewardCell_ui:initLang()
	LabelSmoker:setText(self.m_lblSel, "52226949")
	ButtonSmoker:setText(self.m_btnSelect, "670068")
end

function SeaTradeRewardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SeaTradeRewardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SeaTradeRewardCell_ui:onClickSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelect", pSender, event)
end

return SeaTradeRewardCell_ui

