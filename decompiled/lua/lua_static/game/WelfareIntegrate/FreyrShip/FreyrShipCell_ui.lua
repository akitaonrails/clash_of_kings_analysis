----------------------------
-- Author: Elex
-- Date: 2021-01-27 Wednesday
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
local FreyrShipCell_ui = class("FreyrShipCell_ui")

--#ui propertys


--#function
function FreyrShipCell_ui:create(owner, viewType, paramTable)
	local ret = FreyrShipCell_ui.new()
	CustomUtility:LoadUi("FreyrShipCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FreyrShipCell_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF5, "9700322")
end

function FreyrShipCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FreyrShipCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FreyrShipCell_ui:onClickGotoBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGotoBtn", pSender, event)
end

function FreyrShipCell_ui:onClickGetBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetBtn", pSender, event)
end

return FreyrShipCell_ui

