----------------------------
-- Author: Elex
-- Date: 2018-11-13 Tuesday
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
local Glory6StrengthenLockCell_ui = class("Glory6StrengthenLockCell_ui")

--#ui propertys


--#function
function Glory6StrengthenLockCell_ui:create(owner, viewType, paramTable)
	local ret = Glory6StrengthenLockCell_ui.new()
	CustomUtility:LoadUi("Glory6StrengthenLockCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Glory6StrengthenLockCell_ui:initLang()
end

function Glory6StrengthenLockCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Glory6StrengthenLockCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Glory6StrengthenLockCell_ui:onGotoBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGotoBtnClick", pSender, event)
end

return Glory6StrengthenLockCell_ui

