----------------------------
-- Author: Elex
-- Date: 2024-09-23 Monday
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
local ActivityBlessingTab2Cell_ui = class("ActivityBlessingTab2Cell_ui")

--#ui propertys


--#function
function ActivityBlessingTab2Cell_ui:create(owner, viewType, paramTable)
	local ret = ActivityBlessingTab2Cell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("ActivityBlessingTab2Cell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActivityBlessingTab2Cell_ui:initLang()
end

function ActivityBlessingTab2Cell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityBlessingTab2Cell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActivityBlessingTab2Cell_ui:onBtnGoClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnGoClick", pSender, event)
end

function ActivityBlessingTab2Cell_ui:onBtnGetRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnGetRewardClick", pSender, event)
end

return ActivityBlessingTab2Cell_ui

