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
local TreeDonateCell_ui = class("TreeDonateCell_ui")

--#ui propertys


--#function
function TreeDonateCell_ui:create(owner, viewType, paramTable)
	local ret = TreeDonateCell_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("TreeDonateCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TreeDonateCell_ui:initLang()
end

function TreeDonateCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TreeDonateCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TreeDonateCell_ui:onSubClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSubClick", pSender, event)
end

function TreeDonateCell_ui:onAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick", pSender, event)
end

return TreeDonateCell_ui

