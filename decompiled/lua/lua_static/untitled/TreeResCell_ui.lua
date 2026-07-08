----------------------------
-- Author: Elex
-- Date: 2023-11-20 Monday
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
local TreeResCell_ui = class("TreeResCell_ui")

--#ui propertys


--#function
function TreeResCell_ui:create(owner, viewType, paramTable)
	local ret = TreeResCell_ui.new()
	CustomUtility:DoRes(513, true)
	CustomUtility:LoadUi("TreeResCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TreeResCell_ui:initLang()
end

function TreeResCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TreeResCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TreeResCell_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

return TreeResCell_ui

