----------------------------
-- Author: Elex
-- Date: 2019-10-25 Friday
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
local NewAllRankListView_ui = class("NewAllRankListView_ui")

--#ui propertys


--#function
function NewAllRankListView_ui:create(owner, viewType, paramTable)
	local ret = NewAllRankListView_ui.new()
	CustomUtility:LoadUi("NewAllRankListView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function NewAllRankListView_ui:initLang()
end

function NewAllRankListView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewAllRankListView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewAllRankListView_ui:onRankButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankButtonClick", pSender, event)
end

function NewAllRankListView_ui:onGoogleButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGoogleButtonClick", pSender, event)
end

function NewAllRankListView_ui:onTabButton1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabButton1Click", pSender, event)
end

function NewAllRankListView_ui:onTabButton2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabButton2Click", pSender, event)
end

function NewAllRankListView_ui:onTabButton3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabButton3Click", pSender, event)
end

function NewAllRankListView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.rank.NewAllRankListCell", 1, 10, "NewAllRankListCell")
end

function NewAllRankListView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NewAllRankListView_ui

