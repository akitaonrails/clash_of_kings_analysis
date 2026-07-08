----------------------------
-- Author: Elex
-- Date: 2020-10-19 Monday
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
local RoomCell1_ui = class("RoomCell1_ui")

--#ui propertys


--#function
function RoomCell1_ui:create(owner, viewType, paramTable)
	local ret = RoomCell1_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("WorldCraftRoomCell1.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RoomCell1_ui:initLang()
	ButtonSmoker:setText(self.m_enterBtn, "52034542")
end

function RoomCell1_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RoomCell1_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RoomCell1_ui:onClickKnock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickKnock", pSender, event)
end

function RoomCell1_ui:onClickEnter(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEnter", pSender, event)
end

return RoomCell1_ui

