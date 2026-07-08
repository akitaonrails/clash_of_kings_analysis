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
local RoomView_ui = class("RoomView_ui")

--#ui propertys


--#function
function RoomView_ui:create(owner, viewType, paramTable)
	local ret = RoomView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("WorldCraftRoomView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function RoomView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "671071")
	LabelSmoker:setText(self.m_pLabelTTF83, "52034545")
	LabelSmoker:setText(self.m_pLabelTTF84, "52034536")
	LabelSmoker:setText(self.m_pLabelTTF89, "52034549")
	ButtonSmoker:setText(self.m_leaveBtn, "52034546")
	ButtonSmoker:setText(self.m_startBtn, "52034547")
	ButtonSmoker:setText(self.m_readyBtn, "52034547")
	ButtonSmoker:setText(self.m_enterBtn, "45000271")
end

function RoomView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RoomView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RoomView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function RoomView_ui:onClickReturn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReturn", pSender, event)
end

function RoomView_ui:onClickLeave(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeave", pSender, event)
end

function RoomView_ui:onClickStart(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickStart", pSender, event)
end

function RoomView_ui:onClickReady(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReady", pSender, event)
end

function RoomView_ui:onClickEnter(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEnter", pSender, event)
end

function RoomView_ui:onClickShare(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickShare", pSender, event)
end

function RoomView_ui:onClickSet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSet", pSender, event)
end

function RoomView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView1", "game.worldCraft.room.RoomCell", 1, 6, "WorldCraftRoomCell1")
	TableViewSmoker:createView(self, "m_listView2", "game.worldCraft.room.RoomCell", 1, 6, "WorldCraftRoomCell2")
end

function RoomView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RoomView_ui

