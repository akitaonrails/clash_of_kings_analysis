----------------------------
-- Author: Elex
-- Date: 2023-12-14 Thursday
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
local ArkhamFactoryRoomMapView_ui = class("ArkhamFactoryRoomMapView_ui")

--#ui propertys


--#function
function ArkhamFactoryRoomMapView_ui:create(owner, viewType, paramTable)
	local ret = ArkhamFactoryRoomMapView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("ArkhamFactoryRoomMapView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ArkhamFactoryRoomMapView_ui:initLang()
end

function ArkhamFactoryRoomMapView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ArkhamFactoryRoomMapView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ArkhamFactoryRoomMapView_ui:onAreaEffect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAreaEffect", pSender, event)
end

function ArkhamFactoryRoomMapView_ui:onFacilityEffect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFacilityEffect", pSender, event)
end

function ArkhamFactoryRoomMapView_ui:onOpenResourceView(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOpenResourceView", pSender, event)
end

function ArkhamFactoryRoomMapView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function ArkhamFactoryRoomMapView_ui:onHelpBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpBtnClick", pSender, event)
end

function ArkhamFactoryRoomMapView_ui:initTableView()
	TableViewSmoker:createView(self, "m_effectList", "game.ArkhamFactory.MapView.ArkhamFactoryRoomMapEffectCell", 1, 30, "ArkhamFactoryRoomMapEffectCell")
end

function ArkhamFactoryRoomMapView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ArkhamFactoryRoomMapView_ui

