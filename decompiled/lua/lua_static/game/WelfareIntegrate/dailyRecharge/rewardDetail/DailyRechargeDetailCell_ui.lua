----------------------------
-- Author: Elex
-- Date: 2017-10-18 Wednesday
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
local DailyRechargeDetailCell_ui = class("DailyRechargeDetailCell_ui")

--#ui propertys


--#function
function DailyRechargeDetailCell_ui:create(owner, viewType)
	local ret = DailyRechargeDetailCell_ui.new()
	CustomUtility:LoadUi("DailyRechargeDetailCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DailyRechargeDetailCell_ui:initLang()
end

function DailyRechargeDetailCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DailyRechargeDetailCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DailyRechargeDetailCell_ui

