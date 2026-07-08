----------------------------
-- Author: Elex
-- Date: 2025-03-31 Monday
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
local integrateDailyRechargeCell_V2_ui = class("integrateDailyRechargeCell_V2_ui")

--#ui propertys


--#function
function integrateDailyRechargeCell_V2_ui:create(owner, viewType, paramTable)
	local ret = integrateDailyRechargeCell_V2_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:LoadUi("integrateDailyRechargeCell_V2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function integrateDailyRechargeCell_V2_ui:initLang()
end

function integrateDailyRechargeCell_V2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateDailyRechargeCell_V2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateDailyRechargeCell_V2_ui:onBuyButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButtonClick", pSender, event)
end

return integrateDailyRechargeCell_V2_ui

