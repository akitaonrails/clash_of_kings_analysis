----------------------------
-- Author: Elex
-- Date: 2017-08-15 Tuesday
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
local RechargeContinuousCell_ui = class("RechargeContinuousCell_ui")

--#ui propertys


--#function
function RechargeContinuousCell_ui:create(owner, viewType)
	local ret = RechargeContinuousCell_ui.new()
	CustomUtility:DoRes(305, true)
	CustomUtility:LoadUi("RechargeContinuousCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RechargeContinuousCell_ui:initLang()
end

function RechargeContinuousCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RechargeContinuousCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RechargeContinuousCell_ui:onGetButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetButtonClick", pSender, event)
end

function RechargeContinuousCell_ui:onRechargeButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRechargeButtonClick", pSender, event)
end

return RechargeContinuousCell_ui

