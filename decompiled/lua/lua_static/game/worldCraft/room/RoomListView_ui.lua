----------------------------
-- Author: Elex
-- Date: 2020-10-26 Monday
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
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("WorldCraftRoomListView.ccbi", ret, owner, true, viewType, paramTable)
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
	LabelSmoker:setText(self.m_titleTxt, "671071")
	LabelSmoker:setText(self.m_pLabelTTF75, "52034517")
	LabelSmoker:setText(self.m_pLabelTTF78, "52034520")
	LabelSmoker:setText(self.m_pLabelTTF79, "52034521")
	LabelSmoker:setText(self.m_pLabelTTF80, "52034522")
	LabelSmoker:setText(self.m_pLabelTTF81, "52034523")
	LabelSmoker:setText(self.m_pLabelTTF84, "52034529")
	LabelSmoker:setText(self.m_pLabelTTF91, "52034521")
	LabelSmoker:setText(self.m_filterText1, "52034551")
	LabelSmoker:setText(self.m_filterText2, "52034551")
	LabelSmoker:setText(self.m_filterText3, "52034551")
	LabelSmoker:setText(self.m_pLabelTTF94, "52034538")
	LabelSmoker:setText(self.m_pLabelTTF95, "52034537")
	ButtonSmoker:setText(self.m_refreshBtn, "52034519")
	ButtonSmoker:setText(self.m_onekeyBtn, "52034528")
	ButtonSmoker:setText(self.m_enterBtn, "52034532")
	ButtonSmoker:setText(self.m_createBtn, "52034531")
	ButtonSmoker:setText(self.m_searchBtn, "52034527")
end

function RoomListView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RoomListView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RoomListView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function RoomListView_ui:onClickRefresh(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRefresh", pSender, event)
end

function RoomListView_ui:onClickOnekey(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOnekey", pSender, event)
end

function RoomListView_ui:onClickEnter(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEnter", pSender, event)
end

function RoomListView_ui:onClickCreate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCreate", pSender, event)
end

function RoomListView_ui:onClickSearch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSearch", pSender, event)
end

function RoomListView_ui:onClickFilter1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFilter1", pSender, event)
end

function RoomListView_ui:onClickFilter2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFilter2", pSender, event)
end

function RoomListView_ui:onClickFilter3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFilter3", pSender, event)
end

function RoomListView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.worldCraft.room.RoomListCell", 1, 6, "WorldCraftRoomListCell")
end

function RoomListView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RoomListView_ui

