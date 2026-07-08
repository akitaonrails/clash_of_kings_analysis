----------------------------
-- Author: Elex
-- Date: 2019-01-30 Wednesday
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
local WomensDayMainView_ui = class("WomensDayMainView_ui")

--#ui propertys


--#function
function WomensDayMainView_ui:create(owner, viewType, paramTable)
	local ret = WomensDayMainView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("WomensDayMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function WomensDayMainView_ui:initLang()
end

function WomensDayMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WomensDayMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function WomensDayMainView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function WomensDayMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesMainCell", 0, 4, "FestivalActivitiesMainCell")
end

function WomensDayMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return WomensDayMainView_ui

