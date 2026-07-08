----------------------------
-- Author: Elex
-- Date: 2020-07-24 Friday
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
local CallFriendsShopView_ui = class("CallFriendsShopView_ui")

--#ui propertys


--#function
function CallFriendsShopView_ui:create(owner, viewType, paramTable)
	local ret = CallFriendsShopView_ui.new()
	CustomUtility:LoadUi("CallFriendsShopView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function CallFriendsShopView_ui:initLang()
	LabelSmoker:setText(self.m_btnLabel1, "45005656")
	LabelSmoker:setText(self.m_btnLabel2, "45005657")
end

function CallFriendsShopView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CallFriendsShopView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CallFriendsShopView_ui:onHelpButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpButtonClick", pSender, event)
end

function CallFriendsShopView_ui:onClickBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn1", pSender, event)
end

function CallFriendsShopView_ui:onClickBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn2", pSender, event)
end

function CallFriendsShopView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.FestivalStore.FestivalStoreCell", 1, 5, "FestivalStoreCell")
end

function CallFriendsShopView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CallFriendsShopView_ui

