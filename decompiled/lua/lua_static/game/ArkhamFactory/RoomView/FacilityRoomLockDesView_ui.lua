----------------------------
-- Author: Elex
-- Date: 2024-01-30 Tuesday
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
local FacilityRoomLockDesView_ui = class("FacilityRoomLockDesView_ui")

--#ui propertys


--#function
function FacilityRoomLockDesView_ui:create(owner, viewType, paramTable)
	local ret = FacilityRoomLockDesView_ui.new()
	CustomUtility:LoadUi("FacilityRoomLockDesView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FacilityRoomLockDesView_ui:initLang()
end

function FacilityRoomLockDesView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FacilityRoomLockDesView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FacilityRoomLockDesView_ui:initTableView()
	TableViewSmoker:createView(self, "m_factoryList", "game.ArkhamFactory.RoomView.FacilityCell", 0, 6, "FacilityCell")
end

function FacilityRoomLockDesView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FacilityRoomLockDesView_ui

