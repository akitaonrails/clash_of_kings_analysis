----------------------------
-- Author: Elex
-- Date: 2021-09-03 Friday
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
local RoomWaitView_ui = class("RoomWaitView_ui")

--#ui propertys


--#function
function RoomWaitView_ui:create(owner, viewType, paramTable)
	local ret = RoomWaitView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("BattlefieldRoomWaitView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RoomWaitView_ui:initLang()
	LabelSmoker:setText(self.m_labelMatching, "620041")
end

function RoomWaitView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RoomWaitView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RoomWaitView_ui:onClickCancel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCancel", pSender, event)
end

return RoomWaitView_ui

