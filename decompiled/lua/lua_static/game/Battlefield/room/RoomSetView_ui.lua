----------------------------
-- Author: Elex
-- Date: 2021-07-28 Wednesday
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
local RoomSetView_ui = class("RoomSetView_ui")

--#ui propertys


--#function
function RoomSetView_ui:create(owner, viewType, paramTable)
	local ret = RoomSetView_ui.new()
	CustomUtility:LoadUi("BattlefieldRoomSetView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RoomSetView_ui:initLang()
	ButtonSmoker:setText(self.m_btn1, "confirm")
end

function RoomSetView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RoomSetView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RoomSetView_ui:onClickOk(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOk", pSender, event)
end

function RoomSetView_ui:onClickFilter1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFilter1", pSender, event)
end

function RoomSetView_ui:onClickFilter3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFilter3", pSender, event)
end

function RoomSetView_ui:onQMarkBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onQMarkBtnClick", pSender, event)
end

function RoomSetView_ui:onClickFilter4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFilter4", pSender, event)
end

return RoomSetView_ui

