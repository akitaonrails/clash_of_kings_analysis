----------------------------
-- Author: Elex
-- Date: 2019-11-15 Friday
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
local TreasureMapActStartTradeView_ui = class("TreasureMapActStartTradeView_ui")

--#ui propertys


--#function
function TreasureMapActStartTradeView_ui:create(owner, viewType, paramTable)
	local ret = TreasureMapActStartTradeView_ui.new()
	CustomUtility:LoadUi("TreasureMapActStartTradeView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TreasureMapActStartTradeView_ui:initLang()
	LabelSmoker:setText(self.m_lb1, "670058")
	LabelSmoker:setText(self.m_lb2, "670057")
	LabelSmoker:setText(self.m_lbTitleReward, "670057")
	ButtonSmoker:setText(self.m_btnStartTrade, "670017")
	ButtonSmoker:setText(self.m_btn1, "190055")
	ButtonSmoker:setText(self.m_btn2, "190055")
end

function TreasureMapActStartTradeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TreasureMapActStartTradeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TreasureMapActStartTradeView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function TreasureMapActStartTradeView_ui:onClickStartTrade(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickStartTrade", pSender, event)
end

function TreasureMapActStartTradeView_ui:onClickSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelect", pSender, event)
end

function TreasureMapActStartTradeView_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function TreasureMapActStartTradeView_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

function TreasureMapActStartTradeView_ui:onClickSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelect", pSender, event)
end

return TreasureMapActStartTradeView_ui

