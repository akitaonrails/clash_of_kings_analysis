----------------------------
-- Author: Elex
-- Date: 2023-11-30 Thursday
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
local FamousResCell_ui = class("FamousResCell_ui")

--#ui propertys


--#function
function FamousResCell_ui:create(owner, viewType, paramTable)
	local ret = FamousResCell_ui.new()
	CustomUtility:DoRes(513, true)
	CustomUtility:LoadUi("FamousResCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FamousResCell_ui:initLang()
end

function FamousResCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FamousResCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FamousResCell_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

return FamousResCell_ui

