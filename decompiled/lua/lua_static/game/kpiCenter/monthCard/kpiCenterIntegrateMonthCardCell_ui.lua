----------------------------
-- Author: Elex
-- Date: 2025-04-07 Monday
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
local kpiCenterIntegrateMonthCardCell_ui = class("kpiCenterIntegrateMonthCardCell_ui")

--#ui propertys


--#function
function kpiCenterIntegrateMonthCardCell_ui:create(owner, viewType, paramTable)
	local ret = kpiCenterIntegrateMonthCardCell_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("kpiCenterIntegrateMonthCardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function kpiCenterIntegrateMonthCardCell_ui:initLang()
end

function kpiCenterIntegrateMonthCardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function kpiCenterIntegrateMonthCardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function kpiCenterIntegrateMonthCardCell_ui:onClickReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReward", pSender, event)
end

function kpiCenterIntegrateMonthCardCell_ui:onClickXuFei(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickXuFei", pSender, event)
end

function kpiCenterIntegrateMonthCardCell_ui:onClickAuto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAuto", pSender, event)
end

return kpiCenterIntegrateMonthCardCell_ui

