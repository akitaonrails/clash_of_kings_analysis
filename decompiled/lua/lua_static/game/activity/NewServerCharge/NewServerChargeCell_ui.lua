----------------------------
-- Author: Elex
-- Date: 2025-04-01 Tuesday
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
local NewServerChargeCell_ui = class("NewServerChargeCell_ui")

--#ui propertys


--#function
function NewServerChargeCell_ui:create(owner, viewType, paramTable)
	local ret = NewServerChargeCell_ui.new()
	CustomUtility:DoRes(500, true)
	CustomUtility:LoadUi("NewServerChargeCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewServerChargeCell_ui:initLang()
end

function NewServerChargeCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewServerChargeCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewServerChargeCell_ui:onClickBuy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuy", pSender, event)
end

return NewServerChargeCell_ui

