----------------------------
-- Author: Elex
-- Date: 2018-11-21 Wednesday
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
local ChristmasDayMainView_ui = class("ChristmasDayMainView_ui")

--#ui propertys


--#function
function ChristmasDayMainView_ui:create(owner, viewType, paramTable)
	local ret = ChristmasDayMainView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ChristmasDayMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ChristmasDayMainView_ui:initLang()
end

function ChristmasDayMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChristmasDayMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChristmasDayMainView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function ChristmasDayMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesMainCell", 0, 4, "FestivalActivitiesMainCell")
end

function ChristmasDayMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ChristmasDayMainView_ui

