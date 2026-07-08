----------------------------
-- Author: Elex
-- Date: 2020-04-21 Tuesday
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
local CallFriendsMainView_ui = class("CallFriendsMainView_ui")

--#ui propertys


--#function
function CallFriendsMainView_ui:create(owner, viewType, paramTable)
	local ret = CallFriendsMainView_ui.new()
	CustomUtility:LoadUi("CallFriendsMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function CallFriendsMainView_ui:initLang()
end

function CallFriendsMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CallFriendsMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CallFriendsMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_headTableView", "game.callFriends_v2.CallFriendsMainCell", 0, 8, "CallFriendsMainCell")
end

function CallFriendsMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CallFriendsMainView_ui

