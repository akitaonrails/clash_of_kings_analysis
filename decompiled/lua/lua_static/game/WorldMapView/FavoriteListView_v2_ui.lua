----------------------------
-- Author: Elex
-- Date: 2020-05-09 Saturday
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
local FavoriteListView_v2_ui = class("FavoriteListView_v2_ui")

--#ui propertys


--#function
function FavoriteListView_v2_ui:create(owner, viewType, paramTable)
	local ret = FavoriteListView_v2_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:LoadUi("Lua_FavoriteList_v2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FavoriteListView_v2_ui:initLang()
end

function FavoriteListView_v2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FavoriteListView_v2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FavoriteListView_v2_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function FavoriteListView_v2_ui:onGroupChange1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGroupChange1", pSender, event)
end

function FavoriteListView_v2_ui:onGroupChange2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGroupChange2", pSender, event)
end

function FavoriteListView_v2_ui:onGroupChange3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGroupChange3", pSender, event)
end

function FavoriteListView_v2_ui:onGroupChange4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGroupChange4", pSender, event)
end

function FavoriteListView_v2_ui:onGroupChange5(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGroupChange5", pSender, event)
end

function FavoriteListView_v2_ui:onDelOpration(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDelOpration", pSender, event)
end

function FavoriteListView_v2_ui:onSelectClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelectClick", pSender, event)
end

function FavoriteListView_v2_ui:onUnSelectClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUnSelectClick", pSender, event)
end

function FavoriteListView_v2_ui:onControlButton6(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton6", pSender, event)
end

function FavoriteListView_v2_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.WorldMapView.FavoriteListViewCell_v2", 1, 6, "Lua_FavoriteCell_v2")
end

function FavoriteListView_v2_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FavoriteListView_v2_ui

