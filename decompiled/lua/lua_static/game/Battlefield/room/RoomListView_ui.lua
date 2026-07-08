----------------------------
-- Author: Elex
-- Date: 2021-09-10 Friday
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
local RoomListView_ui = class("RoomListView_ui")

--#ui propertys


--#function
function RoomListView_ui:create(owner, viewType, paramTable)
	local ret = RoomListView_ui.new()
	CustomUtility:LoadUi("BattlefieldRoomListView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function RoomListView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "3200000")
	ButtonSmoker:setText(self.m_pControlButton47, "52145805")
	ButtonSmoker:setText(self.m_pControlButton48, "52145807")
	ButtonSmoker:setText(self.m_quickBtn, "52034528")
end

function RoomListView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RoomListView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RoomListView_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function RoomListView_ui:onClickCreate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCreate", pSender, event)
end

function RoomListView_ui:onClickSearch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSearch", pSender, event)
end

function RoomListView_ui:onClickRefresh(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRefresh", pSender, event)
end

function RoomListView_ui:onClickQuick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickQuick", pSender, event)
end

function RoomListView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.Battlefield.room.RoomListCell", 1, 4, "BattlefieldRoomListCell")
end

function RoomListView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RoomListView_ui

