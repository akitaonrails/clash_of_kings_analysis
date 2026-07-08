----------------------------
-- Author: Elex
-- Date: 2018-08-01 Wednesday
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
local Glory6StrengthenHeadCell_ui = class("Glory6StrengthenHeadCell_ui")

--#ui propertys


--#function
function Glory6StrengthenHeadCell_ui:create(owner, viewType, paramTable)
	local ret = Glory6StrengthenHeadCell_ui.new()
	CustomUtility:LoadUi("Glory6StrengthenCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Glory6StrengthenHeadCell_ui:initLang()
end

function Glory6StrengthenHeadCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Glory6StrengthenHeadCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Glory6StrengthenHeadCell_ui:onClickArmyInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickArmyInfo", pSender, event)
end

return Glory6StrengthenHeadCell_ui

