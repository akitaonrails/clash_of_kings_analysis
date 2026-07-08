----------------------------
-- Author: Elex
-- Date: 2019-02-25 Monday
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
local VoidBattlefieldTroopListView_ui = class("VoidBattlefieldTroopListView_ui")

--#ui propertys


--#function
function VoidBattlefieldTroopListView_ui:create(owner, viewType, paramTable)
	local ret = VoidBattlefieldTroopListView_ui.new()
	CustomUtility:LoadUi("VoidBattlefieldTroopListView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function VoidBattlefieldTroopListView_ui:initLang()
end

function VoidBattlefieldTroopListView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function VoidBattlefieldTroopListView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function VoidBattlefieldTroopListView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function VoidBattlefieldTroopListView_ui:onClickTroopAggregation(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTroopAggregation", pSender, event)
end

function VoidBattlefieldTroopListView_ui:onClickTroopDispatch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTroopDispatch", pSender, event)
end

function VoidBattlefieldTroopListView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function VoidBattlefieldTroopListView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.VoidBattlefield.VoidBattlefieldTroopListCell", 1, 3, "VoidBattlefieldTroopListCell")
end

function VoidBattlefieldTroopListView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return VoidBattlefieldTroopListView_ui

