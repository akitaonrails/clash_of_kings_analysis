----------------------------
-- Author: Elex
-- Date: 2019-05-07 Tuesday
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
local RechargeActCell_ui = class("RechargeActCell_ui")

--#ui propertys


--#function
function RechargeActCell_ui:create(owner, viewType, paramTable)
	local ret = RechargeActCell_ui.new()
	CustomUtility:LoadUi("RechargeActCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RechargeActCell_ui:initLang()
end

function RechargeActCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RechargeActCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RechargeActCell_ui:onGetButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetButtonClick", pSender, event)
end

return RechargeActCell_ui

