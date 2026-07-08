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
local EastRoadDonateView_ui = class("EastRoadDonateView_ui")

--#ui propertys


--#function
function EastRoadDonateView_ui:create(owner, viewType, paramTable)
	local ret = EastRoadDonateView_ui.new()
	CustomUtility:LoadUi("EastRoadDonateView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function EastRoadDonateView_ui:initLang()
end

function EastRoadDonateView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EastRoadDonateView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EastRoadDonateView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.EastRoad.EastRoadDonateCell", 1, 20, "EastRoadDonateCell")
end

function EastRoadDonateView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return EastRoadDonateView_ui

