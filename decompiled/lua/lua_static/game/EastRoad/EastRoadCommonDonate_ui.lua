----------------------------
-- Author: Elex
-- Date: 2021-06-29 Tuesday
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
local EastRoadCommonDonate_ui = class("EastRoadCommonDonate_ui")

--#ui propertys


--#function
function EastRoadCommonDonate_ui:create(owner, viewType, paramTable)
	local ret = EastRoadCommonDonate_ui.new()
	CustomUtility:LoadUi("EastRoadCommonDonate.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function EastRoadCommonDonate_ui:initLang()
	ButtonSmoker:setText(self.m_btnDonate, "52052011")
end

function EastRoadCommonDonate_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EastRoadCommonDonate_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EastRoadCommonDonate_ui:onClickDonateBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDonateBtn", pSender, event)
end

function EastRoadCommonDonate_ui:initTableView()
	TableViewSmoker:createView(self, "m_ItemTV", "game.EastRoad.EastRoadCommonDonateCell", 1, 10, "EastRoadCommonDonateCell")
end

function EastRoadCommonDonate_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return EastRoadCommonDonate_ui

