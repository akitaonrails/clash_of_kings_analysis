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
local KingReturnFriendMissionView_ui = class("KingReturnFriendMissionView_ui")

--#ui propertys


--#function
function KingReturnFriendMissionView_ui:create(owner, viewType, paramTable)
	local ret = KingReturnFriendMissionView_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:LoadUi("KingReturnFriendMissionView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function KingReturnFriendMissionView_ui:initLang()
	LabelSmoker:setText(self.m_tipsLabel, "4250108")
	LabelSmoker:setText(self.m_titleLabel, "4250071")
	ButtonSmoker:setText(self.m_pControlButton31, "102137")
	ButtonSmoker:setText(self.m_contectBtn, "4250070")
	ButtonSmoker:setText(self.m_bindBtn, "4249646")
end

function KingReturnFriendMissionView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingReturnFriendMissionView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingReturnFriendMissionView_ui:onClickUseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUseBtn", pSender, event)
end

function KingReturnFriendMissionView_ui:onClickContectBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickContectBtn", pSender, event)
end

function KingReturnFriendMissionView_ui:onClickBindBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBindBtn", pSender, event)
end

function KingReturnFriendMissionView_ui:onClickLeftBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeftBtn", pSender, event)
end

function KingReturnFriendMissionView_ui:onClickRightBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRightBtn", pSender, event)
end

function KingReturnFriendMissionView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 5, "FestivalActivitiesRewardCell")
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.toNewServer.KingReturnFriendMissionCell", 1, 7, "KingReturnFriendMissionCell")
end

function KingReturnFriendMissionView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return KingReturnFriendMissionView_ui

