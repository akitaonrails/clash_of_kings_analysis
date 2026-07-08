----------------------------
-- Author: Elex
-- Date: 2018-03-27 Tuesday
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
local OneRechargeCell_ui = class("OneRechargeCell_ui")

--#ui propertys


--#function
function OneRechargeCell_ui:create(owner, viewType)
	local ret = OneRechargeCell_ui.new()
	CustomUtility:LoadUi("OneRechargeCell.ccbi", ret, owner, false, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OneRechargeCell_ui:initLang()
end

function OneRechargeCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OneRechargeCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OneRechargeCell_ui:onButton1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButton1Click", pSender, event)
end

function OneRechargeCell_ui:onButton2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButton2Click", pSender, event)
end

return OneRechargeCell_ui

