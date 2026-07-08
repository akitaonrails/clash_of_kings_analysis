----------------------------
-- Author: Elex
-- Date: 2023-06-20 Tuesday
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
local AllianceTransportCell_ui = class("AllianceTransportCell_ui")

--#ui propertys


--#function
function AllianceTransportCell_ui:create(owner, viewType, paramTable)
	local ret = AllianceTransportCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("AllianceTransportCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceTransportCell_ui:initLang()
end

function AllianceTransportCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceTransportCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceTransportCell_ui:onLink(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLink", pSender, event)
end

function AllianceTransportCell_ui:onButtonGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onButtonGo", pSender, event)
end

return AllianceTransportCell_ui

