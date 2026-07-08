----------------------------
-- Author: Elex
-- Date: 2019-02-12 Tuesday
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
local WomensDayMakeCakeNode_ui = class("WomensDayMakeCakeNode_ui")

--#ui propertys


--#function
function WomensDayMakeCakeNode_ui:create(owner, viewType, paramTable)
	local ret = WomensDayMakeCakeNode_ui.new()
	CustomUtility:LoadUi("WomensDayMakeCakeNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WomensDayMakeCakeNode_ui:initLang()
	LabelSmoker:setText(self.m_tipsLbl, "xxx")
	LabelSmoker:setText(self.m_tipsLbl2, "xxx")
end

function WomensDayMakeCakeNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WomensDayMakeCakeNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WomensDayMakeCakeNode_ui:onBtnRewardsClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRewardsClick", pSender, event)
end

function WomensDayMakeCakeNode_ui:onBtnStoreClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnStoreClick", pSender, event)
end

function WomensDayMakeCakeNode_ui:onGetTool1BtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetTool1BtnClick", pSender, event)
end

function WomensDayMakeCakeNode_ui:onGetTool2BtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetTool2BtnClick", pSender, event)
end

function WomensDayMakeCakeNode_ui:onGetTool3BtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetTool3BtnClick", pSender, event)
end

return WomensDayMakeCakeNode_ui

