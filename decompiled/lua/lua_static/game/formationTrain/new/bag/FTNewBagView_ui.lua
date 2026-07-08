----------------------------
-- Author: Elex
-- Date: 2021-02-01 Monday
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
local FTNewBagView_ui = class("FTNewBagView_ui")

--#ui propertys


--#function
function FTNewBagView_ui:create(owner, viewType, paramTable)
	local ret = FTNewBagView_ui.new()
	CustomUtility:LoadUi("FTNewBagView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTNewBagView_ui:initLang()
	ButtonSmoker:setText(self.m_btnFilter, "115014")
	ButtonSmoker:setText(self.m_btnSuit, "9711843")
	ButtonSmoker:setText(self.m_btnBreak, "9711882")
	MarqueeSmoker:setText(self.m_lblTab4, "9712276")
	MarqueeSmoker:setText(self.m_lblTab3, "9712276")
	MarqueeSmoker:setText(self.m_lblTab2, "9712276")
	MarqueeSmoker:setText(self.m_lblTab1, "9712276")
end

function FTNewBagView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTNewBagView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTNewBagView_ui:onClickTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab", pSender, event)
end

function FTNewBagView_ui:onClickTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab", pSender, event)
end

function FTNewBagView_ui:onClickTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab", pSender, event)
end

function FTNewBagView_ui:onClickTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab", pSender, event)
end

function FTNewBagView_ui:onClickTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab", pSender, event)
end

function FTNewBagView_ui:onClickTabGroup(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTabGroup", pSender, event)
end

function FTNewBagView_ui:onClickTabGroup(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTabGroup", pSender, event)
end

function FTNewBagView_ui:onClickTabGroup(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTabGroup", pSender, event)
end

function FTNewBagView_ui:onClickTabGroup(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTabGroup", pSender, event)
end

function FTNewBagView_ui:onClickTabGroup(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTabGroup", pSender, event)
end

function FTNewBagView_ui:onClickTabGroup(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTabGroup", pSender, event)
end

function FTNewBagView_ui:onClickTabGroup(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTabGroup", pSender, event)
end

function FTNewBagView_ui:onClickTabGroup(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTabGroup", pSender, event)
end

function FTNewBagView_ui:onClickTabGroup(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTabGroup", pSender, event)
end

function FTNewBagView_ui:onClickFilter(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFilter", pSender, event)
end

function FTNewBagView_ui:onClickSuit(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSuit", pSender, event)
end

function FTNewBagView_ui:onClickBreakAll(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBreakAll", pSender, event)
end

return FTNewBagView_ui

