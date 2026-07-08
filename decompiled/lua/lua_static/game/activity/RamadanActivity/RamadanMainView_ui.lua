----------------------------
-- Author: Elex
-- Date: 2019-04-12 Friday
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
local RamadanMainView_ui = class("RamadanMainView_ui")

--#ui propertys


--#function
function RamadanMainView_ui:create(owner, viewType, paramTable)
	local ret = RamadanMainView_ui.new()
	CustomUtility:LoadUi("RamadanMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function RamadanMainView_ui:initLang()
end

function RamadanMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RamadanMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RamadanMainView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function RamadanMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesMainCell_v2", 0, 4, "FestivalActivitiesMainCell_v2")
end

function RamadanMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RamadanMainView_ui

