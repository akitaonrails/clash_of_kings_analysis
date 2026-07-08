----------------------------
-- Author: Elex
-- Date: 2018-12-14 Friday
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
local CallOfDragonMainView_ui = class("CallOfDragonMainView_ui")

--#ui propertys


--#function
function CallOfDragonMainView_ui:create(owner, viewType, paramTable)
	local ret = CallOfDragonMainView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("CallOfDragonMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function CallOfDragonMainView_ui:initLang()
end

function CallOfDragonMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CallOfDragonMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CallOfDragonMainView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function CallOfDragonMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesMainCell", 0, 4, "FestivalActivitiesMainCell")
end

function CallOfDragonMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CallOfDragonMainView_ui

