----------------------------
-- Author: Elex
-- Date: 2020-08-04 Tuesday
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
local FlowerMainView_ui = class("FlowerMainView_ui")

--#ui propertys


--#function
function FlowerMainView_ui:create(owner, viewType, paramTable)
	local ret = FlowerMainView_ui.new()
	CustomUtility:LoadUi("FlowerMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FlowerMainView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "42600001")
	ButtonSmoker:setText(self.m_localBtn, "41576278")
	ButtonSmoker:setText(self.m_globalBtn, "41576277")
	ButtonSmoker:setText(self.m_pageBtn1, "42600001")
	ButtonSmoker:setText(self.m_pageBtn2, "42600002")
	ButtonSmoker:setText(self.m_pageBtn3, "42600003")
end

function FlowerMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FlowerMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FlowerMainView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function FlowerMainView_ui:onClickLocal(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLocal", pSender, event)
end

function FlowerMainView_ui:onClickGlobal(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGlobal", pSender, event)
end

function FlowerMainView_ui:onClickPage1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage1", pSender, event)
end

function FlowerMainView_ui:onClickPage2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage2", pSender, event)
end

function FlowerMainView_ui:onClickPage3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage3", pSender, event)
end

return FlowerMainView_ui

