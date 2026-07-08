----------------------------
-- Author: Elex
-- Date: 2024-12-12 Thursday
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
local ActivityBlessingView_ui = class("ActivityBlessingView_ui")

--#ui propertys


--#function
function ActivityBlessingView_ui:create(owner, viewType, paramTable)
	local ret = ActivityBlessingView_ui.new()
	CustomUtility:DoRes(500, true)
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("ActivityBlessingView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActivityBlessingView_ui:initLang()
end

function ActivityBlessingView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityBlessingView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActivityBlessingView_ui:onBtnHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnHelpClick", pSender, event)
end

function ActivityBlessingView_ui:onBtnGiftBoxClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnGiftBoxClick", pSender, event)
end

function ActivityBlessingView_ui:onBtnRechargeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRechargeClick", pSender, event)
end

function ActivityBlessingView_ui:onBtnTab1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnTab1Click", pSender, event)
end

function ActivityBlessingView_ui:onBtnTab2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnTab2Click", pSender, event)
end

function ActivityBlessingView_ui:onBtnTab3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnTab3Click", pSender, event)
end

function ActivityBlessingView_ui:onBtnGetAllClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnGetAllClick", pSender, event)
end

return ActivityBlessingView_ui

