----------------------------
-- Author: Elex
-- Date: 2019-04-24 Wednesday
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
local RacingPersonInfo_ui = class("RacingPersonInfo_ui")

--#ui propertys


--#function
function RacingPersonInfo_ui:create(owner, viewType, paramTable)
	local ret = RacingPersonInfo_ui.new()
	CustomUtility:LoadUi("RacingPersonInfo.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)

	ret:initTableView()

	return ret
end

function RacingPersonInfo_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RacingPersonInfo_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RacingPersonInfo_ui:onCleanup()
	NodeSmoker:forwardFunction(self, "onCleanup")
end

function RacingPersonInfo_ui:initTableView()
	--/Users/tangwen/Documents/my_projects/cok/client/IF/Resources/lua_static/game/tournament/RacingPersonInfoCell.lua
	TableViewSmoker:createView(self, "m_contentTable", "game.tournament.RacingPersonInfoCell", cc.SCROLLVIEW_DIRECTION_VERTICAL, 4, "RacingPersonInfoCell")
end

function RacingPersonInfo_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

function RacingPersonInfo_ui:onRewardButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButtonClick", pSender, event)
end

function RacingPersonInfo_ui:onRankDetail(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankDetail", pSender, event)
end

function RacingPersonInfo_ui:onDailyRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDailyRankClick", pSender, event)
end

function RacingPersonInfo_ui:onSeasonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSeasonClick", pSender, event)
end


return RacingPersonInfo_ui

