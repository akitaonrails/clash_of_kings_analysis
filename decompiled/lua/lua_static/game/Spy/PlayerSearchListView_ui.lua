----------------------------
-- Author: Elex
-- Date: 2018-04-24 Tuesday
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
local PlayerSearchListView_ui = class("PlayerSearchListView_ui")

--#ui propertys


--#function
function PlayerSearchListView_ui:create(owner, viewType, paramTable)
	local ret = PlayerSearchListView_ui.new()
	CustomUtility:LoadUi("PlayerSearchListView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function PlayerSearchListView_ui:initLang()
end

function PlayerSearchListView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PlayerSearchListView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PlayerSearchListView_ui:onClickCloseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCloseBtn", pSender, event)
end

function PlayerSearchListView_ui:onOkBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkBtnClick", pSender, event)
end

function PlayerSearchListView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.Spy.PlayerSearchListCell", 1, 10, "PlayerSearchListCell")
end

function PlayerSearchListView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return PlayerSearchListView_ui

