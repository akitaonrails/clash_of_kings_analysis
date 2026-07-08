----------------------------
-- Author: Elex
-- Date: 2023-05-30 Tuesday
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
local BackServerInviteCell_ui = class("BackServerInviteCell_ui")

--#ui propertys


--#function
function BackServerInviteCell_ui:create(owner, viewType, paramTable)
	local ret = BackServerInviteCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("BackServerInviteCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function BackServerInviteCell_ui:initLang()
end

function BackServerInviteCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BackServerInviteCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BackServerInviteCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_type2List", "game.activity.backserver.invite.BackServerInviteIconCell", 0, 5, "BackServerInviteIconCell")
	TableViewSmoker:createView(self, "m_type1List", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 5, "FestivalActivitiesRewardCell")
end

function BackServerInviteCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return BackServerInviteCell_ui

