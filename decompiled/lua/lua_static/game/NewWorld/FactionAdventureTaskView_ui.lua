----------------------------
-- Author: Elex
-- Date: 2023-09-22 Friday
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
local FactionAdventureTaskView_ui = class("FactionAdventureTaskView_ui")

--#ui propertys


--#function
function FactionAdventureTaskView_ui:create(owner, viewType, paramTable)
	local ret = FactionAdventureTaskView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FactionAdventureTaskView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FactionAdventureTaskView_ui:initLang()
end

function FactionAdventureTaskView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FactionAdventureTaskView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FactionAdventureTaskView_ui:onCloseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtn", pSender, event)
end

function FactionAdventureTaskView_ui:initTableView()
	TableViewSmoker:createView(self, "m_rewardList", "game.activity.CallFriends.CallFriendsRewardCell", 0, 5, "CallFriendsRewardCell")
end

function FactionAdventureTaskView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FactionAdventureTaskView_ui

