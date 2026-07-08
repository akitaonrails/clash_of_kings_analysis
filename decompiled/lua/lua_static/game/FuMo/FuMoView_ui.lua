----------------------------
-- Author: Elex
-- Date: 2018-11-27 Tuesday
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
local FuMoView_ui = class("FuMoView_ui")

--#ui propertys


--#function
function FuMoView_ui:create(owner, viewType, paramTable)
	local ret = FuMoView_ui.new()
	CustomUtility:LoadUi("FuMoView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FuMoView_ui:initLang()
	LabelSmoker:setText(self.m_labelReborn, "9200690")
	ButtonSmoker:setText(self.m_oneKeyfumoBtn, "9200720")
end

function FuMoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FuMoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FuMoView_ui:onTipsButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipsButtonClick", pSender, event)
end

function FuMoView_ui:onFuMoButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFuMoButtonClick", pSender, event)
end

function FuMoView_ui:onAddButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddButtonClick", pSender, event)
end

function FuMoView_ui:onHelpBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpBtnClick", pSender, event)
end

function FuMoView_ui:onRebornButtonClick2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRebornButtonClick2", pSender, event)
end

function FuMoView_ui:onOneKeyFuMoBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOneKeyFuMoBtnClick", pSender, event)
end

return FuMoView_ui

