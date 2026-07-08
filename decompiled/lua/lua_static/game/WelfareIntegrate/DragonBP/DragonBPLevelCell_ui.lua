----------------------------
-- Author: Elex
-- Date: 2021-06-02 Wednesday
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
local DragonBPLevelCell_ui = class("DragonBPLevelCell_ui")

--#ui propertys


--#function
function DragonBPLevelCell_ui:create(owner, viewType, paramTable)
	local ret = DragonBPLevelCell_ui.new()
	CustomUtility:LoadUi("DragonBPLevelCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonBPLevelCell_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF50, "164236")
	LabelSmoker:setText(self.m_pLabelTTF45, "164234")
	LabelSmoker:setText(self.m_pLabelTTF51, "164236")
	LabelSmoker:setText(self.m_pLabelTTF46, "164234")
	LabelSmoker:setText(self.m_pLabelTTF52, "164236")
	LabelSmoker:setText(self.m_pLabelTTF47, "164234")
	LabelSmoker:setText(self.m_pLabelTTF48, "164234")
end

function DragonBPLevelCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBPLevelCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBPLevelCell_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function DragonBPLevelCell_ui:onClickBtnLock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnLock", pSender, event)
end

function DragonBPLevelCell_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function DragonBPLevelCell_ui:onClickBtnLock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnLock", pSender, event)
end

function DragonBPLevelCell_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function DragonBPLevelCell_ui:onClickBtnLock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnLock", pSender, event)
end

return DragonBPLevelCell_ui

