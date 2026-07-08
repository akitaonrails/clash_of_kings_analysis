----------------------------
-- Author: Elex
-- Date: 2023-05-10 Wednesday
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
local AtlantisBossRaidOverWinView_ui = class("AtlantisBossRaidOverWinView_ui")

--#ui propertys


--#function
function AtlantisBossRaidOverWinView_ui:create(owner, viewType, paramTable)
	local ret = AtlantisBossRaidOverWinView_ui.new()
	CustomUtility:LoadUi("AtlantisBossRaidOverWinView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AtlantisBossRaidOverWinView_ui:initLang()
end

function AtlantisBossRaidOverWinView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AtlantisBossRaidOverWinView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AtlantisBossRaidOverWinView_ui:onCloseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseClick", pSender, event)
end

function AtlantisBossRaidOverWinView_ui:initTableView()
	TableViewSmoker:createView(self, "m_rewardList", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 10, "FestivalActivitiesRewardCell")
end

function AtlantisBossRaidOverWinView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AtlantisBossRaidOverWinView_ui

