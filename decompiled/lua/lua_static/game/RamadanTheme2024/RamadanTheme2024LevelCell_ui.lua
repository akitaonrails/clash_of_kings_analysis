----------------------------
-- Author: Elex
-- Date: 2024-06-05 Wednesday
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
local RamadanTheme2024LevelCell_ui = class("RamadanTheme2024LevelCell_ui")

--#ui propertys


--#function
function RamadanTheme2024LevelCell_ui:create(owner, viewType, paramTable)
	local ret = RamadanTheme2024LevelCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("RamadanTheme2024LevelCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RamadanTheme2024LevelCell_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF50, "164236")
	LabelSmoker:setText(self.m_pLabelTTF45, "164234")
	LabelSmoker:setText(self.m_pLabelTTF51, "164236")
	LabelSmoker:setText(self.m_pLabelTTF46, "164234")
	LabelSmoker:setText(self.m_pLabelTTF52, "164236")
	LabelSmoker:setText(self.m_pLabelTTF47, "164234")
	LabelSmoker:setText(self.m_pLabelTTF53, "164236")
	LabelSmoker:setText(self.m_pLabelTTF47, "164234")
end

function RamadanTheme2024LevelCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RamadanTheme2024LevelCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RamadanTheme2024LevelCell_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function RamadanTheme2024LevelCell_ui:onBuyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyClick", pSender, event)
end

function RamadanTheme2024LevelCell_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function RamadanTheme2024LevelCell_ui:onControlButton60(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton60", pSender, event)
end

function RamadanTheme2024LevelCell_ui:onBuyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyClick", pSender, event)
end

function RamadanTheme2024LevelCell_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function RamadanTheme2024LevelCell_ui:onControlButton60(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton60", pSender, event)
end

function RamadanTheme2024LevelCell_ui:onBuyClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyClick", pSender, event)
end

function RamadanTheme2024LevelCell_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function RamadanTheme2024LevelCell_ui:onControlButton60(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton60", pSender, event)
end

return RamadanTheme2024LevelCell_ui

