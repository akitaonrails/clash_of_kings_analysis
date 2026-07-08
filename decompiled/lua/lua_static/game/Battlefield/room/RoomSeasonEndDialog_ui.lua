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
local RoomSeasonEndDialog_ui = class("RoomSeasonEndDialog_ui")

--#ui propertys


--#function
function RoomSeasonEndDialog_ui:create(owner, viewType, paramTable)
	local ret = RoomSeasonEndDialog_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("BattlefieldRoomSeasonEndDialog.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RoomSeasonEndDialog_ui:initLang()
end

function RoomSeasonEndDialog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RoomSeasonEndDialog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return RoomSeasonEndDialog_ui

