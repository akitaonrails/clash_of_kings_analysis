----------------------------
-- Author: Elex
-- Date: 2023-05-17 Wednesday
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
local AtlantisBossRaidMainView_ui = class("AtlantisBossRaidMainView_ui")

--#ui propertys


--#function
function AtlantisBossRaidMainView_ui:create(owner, viewType, paramTable)
	local ret = AtlantisBossRaidMainView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("AtlantisBossRaidMainView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AtlantisBossRaidMainView_ui:initLang()
end

function AtlantisBossRaidMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AtlantisBossRaidMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AtlantisBossRaidMainView_ui:onRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankClick", pSender, event)
end

function AtlantisBossRaidMainView_ui:onPlayDesClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPlayDesClick", pSender, event)
end

function AtlantisBossRaidMainView_ui:onPlayClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPlayClick", pSender, event)
end

function AtlantisBossRaidMainView_ui:onPlayClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPlayClick", pSender, event)
end

function AtlantisBossRaidMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_rewardList", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 10, "FestivalActivitiesRewardCell")
end

function AtlantisBossRaidMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AtlantisBossRaidMainView_ui

