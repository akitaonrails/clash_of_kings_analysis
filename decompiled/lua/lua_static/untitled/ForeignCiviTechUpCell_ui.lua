----------------------------
-- Author: Elex
-- Date: 2024-11-01 Friday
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
local ForeignCiviTechUpCell_ui = class("ForeignCiviTechUpCell_ui")

--#ui propertys


--#function
function ForeignCiviTechUpCell_ui:create(owner, viewType, paramTable)
	local ret = ForeignCiviTechUpCell_ui.new()
	CustomUtility:LoadUi("ForeignCiviTechUpCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ForeignCiviTechUpCell_ui:initLang()
end

function ForeignCiviTechUpCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ForeignCiviTechUpCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ForeignCiviTechUpCell_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

function ForeignCiviTechUpCell_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

return ForeignCiviTechUpCell_ui

