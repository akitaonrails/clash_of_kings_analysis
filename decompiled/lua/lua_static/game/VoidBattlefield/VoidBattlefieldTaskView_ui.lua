----------------------------
-- Author: Elex
-- Date: 2019-02-19 Tuesday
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
local VoidBattlefieldTaskView_ui = class("VoidBattlefieldTaskView_ui")

--#ui propertys


--#function
function VoidBattlefieldTaskView_ui:create(owner, viewType, paramTable)
	local ret = VoidBattlefieldTaskView_ui.new()
	CustomUtility:LoadUi("VoidBattlefieldTaskView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function VoidBattlefieldTaskView_ui:initLang()
end

function VoidBattlefieldTaskView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function VoidBattlefieldTaskView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function VoidBattlefieldTaskView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function VoidBattlefieldTaskView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function VoidBattlefieldTaskView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.VoidBattlefield.VoidBattlefieldTaskCell", 1, 4, "VoidBattlefieldTaskCell")
end

function VoidBattlefieldTaskView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return VoidBattlefieldTaskView_ui

