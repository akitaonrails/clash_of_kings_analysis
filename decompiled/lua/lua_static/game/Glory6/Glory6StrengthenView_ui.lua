----------------------------
-- Author: Elex
-- Date: 2021-08-17 Tuesday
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
local Glory6StrengthenView_ui = class("Glory6StrengthenView_ui")

--#ui propertys


--#function
function Glory6StrengthenView_ui:create(owner, viewType, paramTable)
	local ret = Glory6StrengthenView_ui.new()
	CustomUtility:DoRes(100, true)
	CustomUtility:DoRes(4, true)
	CustomUtility:LoadUi("Glory6StrengthenListView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Glory6StrengthenView_ui:initLang()
	LabelSmoker:setText(self.m_blessTitle, "9711210")
	LabelSmoker:setText(self.m_btnLabel, "9711210")
end

function Glory6StrengthenView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Glory6StrengthenView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Glory6StrengthenView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function Glory6StrengthenView_ui:onClickBless(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBless", pSender, event)
end

function Glory6StrengthenView_ui:onStatusCardBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onStatusCardBtn", pSender, event)
end

return Glory6StrengthenView_ui

