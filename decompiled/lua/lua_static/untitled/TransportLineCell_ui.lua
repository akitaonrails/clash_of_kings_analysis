----------------------------
-- Author: Elex
-- Date: 2023-07-05 Wednesday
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
local TransportLineCell_ui = class("TransportLineCell_ui")

--#ui propertys


--#function
function TransportLineCell_ui:create(owner, viewType, paramTable)
	local ret = TransportLineCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TransportLineCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TransportLineCell_ui:initLang()
end

function TransportLineCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TransportLineCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TransportLineCell_ui:onControlDel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlDel", pSender, event)
end

function TransportLineCell_ui:onButtonGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonGo", pSender, event)
end

return TransportLineCell_ui

