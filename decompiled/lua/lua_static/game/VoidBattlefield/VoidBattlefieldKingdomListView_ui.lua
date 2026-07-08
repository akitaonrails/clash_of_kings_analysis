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
local VoidBattlefieldKingdomListView_ui = class("VoidBattlefieldKingdomListView_ui")

--#ui propertys


--#function
function VoidBattlefieldKingdomListView_ui:create(owner, viewType, paramTable)
	local ret = VoidBattlefieldKingdomListView_ui.new()
	CustomUtility:LoadUi("VoidBattlefieldKingdomListView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function VoidBattlefieldKingdomListView_ui:initLang()
end

function VoidBattlefieldKingdomListView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function VoidBattlefieldKingdomListView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function VoidBattlefieldKingdomListView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function VoidBattlefieldKingdomListView_ui:onClickTroopList(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTroopList", pSender, event)
end

function VoidBattlefieldKingdomListView_ui:onClickTroopDispatch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTroopDispatch", pSender, event)
end

function VoidBattlefieldKingdomListView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function VoidBattlefieldKingdomListView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.VoidBattlefield.VoidBattlefieldKingdomListCell", 1, 4, "VoidBattlefieldKingdomListCell")
end

function VoidBattlefieldKingdomListView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return VoidBattlefieldKingdomListView_ui

