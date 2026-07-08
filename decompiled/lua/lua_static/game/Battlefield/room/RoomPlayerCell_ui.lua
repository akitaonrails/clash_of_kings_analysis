----------------------------
-- Author: Elex
-- Date: 2021-07-14 Wednesday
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
local RoomPlayerCell_ui = class("RoomPlayerCell_ui")

--#ui propertys


--#function
function RoomPlayerCell_ui:create(owner, viewType, paramTable)
	local ret = RoomPlayerCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("BattlefieldRoomPlayerCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RoomPlayerCell_ui:initLang()
end

function RoomPlayerCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RoomPlayerCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RoomPlayerCell_ui:onClickExchange(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExchange", pSender, event)
end

function RoomPlayerCell_ui:onClickKnock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickKnock", pSender, event)
end

return RoomPlayerCell_ui

