----------------------------
-- Author: Elex
-- Date: 2024-10-24 Thursday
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
local StoreBagTabCell_ui = class("StoreBagTabCell_ui")

--#ui propertys


--#function
function StoreBagTabCell_ui:create(owner, viewType, paramTable)
	local ret = StoreBagTabCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("StoreBagTabCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function StoreBagTabCell_ui:initLang()
end

function StoreBagTabCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StoreBagTabCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function StoreBagTabCell_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

return StoreBagTabCell_ui

