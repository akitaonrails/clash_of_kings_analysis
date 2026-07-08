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
local Glory6StrengthenLockView_ui = class("Glory6StrengthenLockView_ui")

--#ui propertys


--#function
function Glory6StrengthenLockView_ui:create(owner, viewType, paramTable)
	local ret = Glory6StrengthenLockView_ui.new()
	CustomUtility:LoadUi("Glory6StrengthenLockView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function Glory6StrengthenLockView_ui:initLang()
end

function Glory6StrengthenLockView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Glory6StrengthenLockView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Glory6StrengthenLockView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function Glory6StrengthenLockView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.Glory6.Glory6StrengthenLockCell", 1, 4, "Glory6StrengthenLockCell")
end

function Glory6StrengthenLockView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return Glory6StrengthenLockView_ui

