----------------------------
-- Author: Elex
-- Date: 2020-02-14 Friday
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
local FlowerSendView_ui = class("FlowerSendView_ui")

--#ui propertys


--#function
function FlowerSendView_ui:create(owner, viewType, paramTable)
	local ret = FlowerSendView_ui.new()
	CustomUtility:DoRes(503, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("FlowerSendView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FlowerSendView_ui:initLang()
	LabelSmoker:setText(self.m_info1Label, "164251")
	LabelSmoker:setText(self.m_titleTxt, "42600001")
	ButtonSmoker:setText(self.m_helpBtn, "9450289")
end

function FlowerSendView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FlowerSendView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FlowerSendView_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function FlowerSendView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

return FlowerSendView_ui

