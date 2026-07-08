----------------------------
-- Author: Elex
-- Date: 2025-05-19 Monday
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
local integrateMonthCardCell_ui = class("integrateMonthCardCell_ui")

--#ui propertys


--#function
function integrateMonthCardCell_ui:create(owner, viewType, paramTable)
	local ret = integrateMonthCardCell_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("integrateMonthCardCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function integrateMonthCardCell_ui:initLang()
end

function integrateMonthCardCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function integrateMonthCardCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function integrateMonthCardCell_ui:onClickReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReward", pSender, event)
end

function integrateMonthCardCell_ui:onClickXuFei(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickXuFei", pSender, event)
end

function integrateMonthCardCell_ui:onClickAuto(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAuto", pSender, event)
end

return integrateMonthCardCell_ui

