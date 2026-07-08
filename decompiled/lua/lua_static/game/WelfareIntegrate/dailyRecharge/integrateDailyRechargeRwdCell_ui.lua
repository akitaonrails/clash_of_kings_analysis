----------------------------
-- Author: Elex
-- Date: 2018-09-13 Thursday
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
local integrateDailyRechargeRwdCell_ui = class("integrateDailyRechargeRwdCell_ui")

--#ui propertys


--#function
function integrateDailyRechargeRwdCell_ui:create(owner, viewType, paramTable)
	local ret = integrateDailyRechargeRwdCell_ui.new()
	CustomUtility:LoadUi("integrateDailyRechargeRwdCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function integrateDailyRechargeRwdCell_ui:initLang()
end

function integrateDailyRechargeRwdCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateDailyRechargeRwdCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return integrateDailyRechargeRwdCell_ui

