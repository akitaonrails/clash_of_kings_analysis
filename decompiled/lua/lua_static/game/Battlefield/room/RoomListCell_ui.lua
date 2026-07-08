----------------------------
-- Author: Elex
-- Date: 2021-07-19 Monday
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
local RoomListCell_ui = class("RoomListCell_ui")

--#ui propertys


--#function
function RoomListCell_ui:create(owner, viewType, paramTable)
	local ret = RoomListCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("BattlefieldRoomListCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RoomListCell_ui:initLang()
end

function RoomListCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RoomListCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return RoomListCell_ui

