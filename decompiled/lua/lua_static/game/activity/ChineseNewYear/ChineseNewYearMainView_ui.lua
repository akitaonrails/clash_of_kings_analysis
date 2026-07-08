----------------------------
-- Author: Elex
-- Date: 2019-01-16 Wednesday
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
local ChineseNewYearMainView_ui = class("ChineseNewYearMainView_ui")

--#ui propertys


--#function
function ChineseNewYearMainView_ui:create(owner, viewType, paramTable)
	local ret = ChineseNewYearMainView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("ChineseNewYearMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ChineseNewYearMainView_ui:initLang()
end

function ChineseNewYearMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ChineseNewYearMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ChineseNewYearMainView_ui:onTipClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipClickHelp", pSender, event)
end

function ChineseNewYearMainView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function ChineseNewYearMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesMainCell", 0, 4, "FestivalActivitiesMainCell")
end

function ChineseNewYearMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ChineseNewYearMainView_ui

