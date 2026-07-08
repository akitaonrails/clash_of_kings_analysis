----------------------------
-- Author: Elex
-- Date: 2019-01-28 Monday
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
local KingReturnFriendMissionCell_ui = class("KingReturnFriendMissionCell_ui")

--#ui propertys


--#function
function KingReturnFriendMissionCell_ui:create(owner, viewType, paramTable)
	local ret = KingReturnFriendMissionCell_ui.new()
	CustomUtility:LoadUi("KingReturnFriendMissionCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function KingReturnFriendMissionCell_ui:initLang()
end

function KingReturnFriendMissionCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingReturnFriendMissionCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingReturnFriendMissionCell_ui:onGotoButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGotoButtonClick", pSender, event)
end

function KingReturnFriendMissionCell_ui:onGetButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetButtonClick", pSender, event)
end

function KingReturnFriendMissionCell_ui:onClickRwdBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRwdBtn", pSender, event)
end

function KingReturnFriendMissionCell_ui:onGotoButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGotoButtonClick", pSender, event)
end

function KingReturnFriendMissionCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 10, "FestivalActivitiesRewardCell")
end

function KingReturnFriendMissionCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return KingReturnFriendMissionCell_ui

