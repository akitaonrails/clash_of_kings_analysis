----------------------------
-- Author: Elex
-- Date: 2021-06-21 Monday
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
local PinnaclePersonInfo_ui = class("PinnaclePersonInfo_ui")

--#ui propertys


--#function
function PinnaclePersonInfo_ui:create(owner, viewType, paramTable)
	local ret = PinnaclePersonInfo_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("PinnaclePersonInfo.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function PinnaclePersonInfo_ui:initLang()
end

function PinnaclePersonInfo_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PinnaclePersonInfo_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PinnaclePersonInfo_ui:onRankDetail(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankDetail", pSender, event)
end

function PinnaclePersonInfo_ui:onRewardButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButtonClick", pSender, event)
end

function PinnaclePersonInfo_ui:onSeasonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSeasonClick", pSender, event)
end

function PinnaclePersonInfo_ui:initTableView()
	TableViewSmoker:createView(self, "m_contentTable", "game.tournament.RacingPersonInfoCell", 2, 2, "RacingPersonInfoCell")
end

function PinnaclePersonInfo_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return PinnaclePersonInfo_ui

