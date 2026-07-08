----------------------------
-- Author: Elex
-- Date: 2022-02-22 Tuesday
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
local integrateUpDirectView_ui = class("integrateUpDirectView_ui")

--#ui propertys


--#function
function integrateUpDirectView_ui:create(owner, viewType, paramTable)
	local ret = integrateUpDirectView_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("integrateUpDirectView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function integrateUpDirectView_ui:initLang()
	ButtonSmoker:setText(self.m_pageBtn1, "41576277")
	ButtonSmoker:setText(self.m_pageBtn2, "41576278")
	ButtonSmoker:setText(self.m_upBtn, "52237506")
end

function integrateUpDirectView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateUpDirectView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateUpDirectView_ui:onClickPage1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage1", pSender, event)
end

function integrateUpDirectView_ui:onClickPage2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage2", pSender, event)
end

function integrateUpDirectView_ui:onClickUp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUp", pSender, event)
end

function integrateUpDirectView_ui:onClickBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn1", pSender, event)
end

function integrateUpDirectView_ui:onClickBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn2", pSender, event)
end

function integrateUpDirectView_ui:onClickBtn3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn3", pSender, event)
end

return integrateUpDirectView_ui

