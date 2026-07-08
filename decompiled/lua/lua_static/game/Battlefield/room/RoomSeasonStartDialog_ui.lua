----------------------------
-- Author: Elex
-- Date: 2021-09-08 Wednesday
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
local RoomSeasonStartDialog_ui = class("RoomSeasonStartDialog_ui")

--#ui propertys


--#function
function RoomSeasonStartDialog_ui:create(owner, viewType, paramTable)
	local ret = RoomSeasonStartDialog_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("BattlefieldRoomSeasonStartDialog.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RoomSeasonStartDialog_ui:initLang()
end

function RoomSeasonStartDialog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RoomSeasonStartDialog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return RoomSeasonStartDialog_ui

