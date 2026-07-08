----------------------------
-- Author: Elex
-- Date: 2025-04-08 Tuesday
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
local TreasureMapActSelectLayer_ui = class("TreasureMapActSelectLayer_ui")

--#ui propertys


--#function
function TreasureMapActSelectLayer_ui:create(owner, viewType, paramTable)
	local ret = TreasureMapActSelectLayer_ui.new()
	CustomUtility:LoadUi("TreasureMapActSelectLayer.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TreasureMapActSelectLayer_ui:initLang()
	LabelSmoker:setText(self.m_lTitleLabel, "221054")
	LabelSmoker:setText(self.m_lLabel1, "119043")
	LabelSmoker:setText(self.m_lLabel2, "119044")
	LabelSmoker:setText(self.m_lLabel3, "119045")
	LabelSmoker:setText(self.m_lLabel4, "119046")
	LabelSmoker:setText(self.m_lLabel5, "119047")
	LabelSmoker:setText(self.m_lLabel6, "119048")
	LabelSmoker:setText(self.m_rTitleLabel, "670071")
	LabelSmoker:setText(self.m_rLabel3, "670072")
	LabelSmoker:setText(self.m_rLabel2, "670073")
	LabelSmoker:setText(self.m_rLabel4, "670074")
	LabelSmoker:setText(self.m_rLabel1, "670075")
	LabelSmoker:setText(self.m_rLabel5, "670076")
	LabelSmoker:setText(self.m_rLabel6, "670076")
	LabelSmoker:setText(self.m_allLabel, "102145")
	ButtonSmoker:setText(self.m_yesButton, "101274")
end

function TreasureMapActSelectLayer_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TreasureMapActSelectLayer_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TreasureMapActSelectLayer_ui:onLButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLButtonClick", pSender, event)
end

function TreasureMapActSelectLayer_ui:onLButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLButtonClick", pSender, event)
end

function TreasureMapActSelectLayer_ui:onLButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLButtonClick", pSender, event)
end

function TreasureMapActSelectLayer_ui:onLButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLButtonClick", pSender, event)
end

function TreasureMapActSelectLayer_ui:onLButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLButtonClick", pSender, event)
end

function TreasureMapActSelectLayer_ui:onLButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLButtonClick", pSender, event)
end

function TreasureMapActSelectLayer_ui:onRButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRButtonClick", pSender, event)
end

function TreasureMapActSelectLayer_ui:onRButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRButtonClick", pSender, event)
end

function TreasureMapActSelectLayer_ui:onRButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRButtonClick", pSender, event)
end

function TreasureMapActSelectLayer_ui:onRButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRButtonClick", pSender, event)
end

function TreasureMapActSelectLayer_ui:onRButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRButtonClick", pSender, event)
end

function TreasureMapActSelectLayer_ui:onRButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRButtonClick", pSender, event)
end

function TreasureMapActSelectLayer_ui:onAllButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAllButtonClick", pSender, event)
end

function TreasureMapActSelectLayer_ui:onYesButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onYesButtonClick", pSender, event)
end

return TreasureMapActSelectLayer_ui

