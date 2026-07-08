----------------------------
-- Author: Elex
-- Date: 2025-05-26 Monday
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
local Glory6StrengthenPopupView_v2025_ui = class("Glory6StrengthenPopupView_v2025_ui")

--#ui propertys


--#function
function Glory6StrengthenPopupView_v2025_ui:create(owner, viewType, paramTable)
	local ret = Glory6StrengthenPopupView_v2025_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("Glory6StrengthenPopupView_v2025.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Glory6StrengthenPopupView_v2025_ui:initLang()
	MarqueeSmoker:setText(self.m_btnLabel, "9711210")
end

function Glory6StrengthenPopupView_v2025_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Glory6StrengthenPopupView_v2025_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Glory6StrengthenPopupView_v2025_ui:onClickSrenth(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSrenth", pSender, event)
end

function Glory6StrengthenPopupView_v2025_ui:onClickAddResource(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAddResource", pSender, event)
end

function Glory6StrengthenPopupView_v2025_ui:onClickBless(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBless", pSender, event)
end

function Glory6StrengthenPopupView_v2025_ui:onClickUseExpItem(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUseExpItem", pSender, event)
end

function Glory6StrengthenPopupView_v2025_ui:onGotoActivity(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGotoActivity", pSender, event)
end

return Glory6StrengthenPopupView_v2025_ui

