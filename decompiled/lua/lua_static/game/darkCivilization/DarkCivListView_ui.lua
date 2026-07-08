----------------------------
-- Author: Elex
-- Date: 2020-01-15 Wednesday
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
local DarkCivListView_ui = class("DarkCivListView_ui")

--#ui propertys


--#function
function DarkCivListView_ui:create(owner, viewType, paramTable)
	local ret = DarkCivListView_ui.new()
	CustomUtility:LoadUi("DarkCivListView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DarkCivListView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "9711810")
	ButtonSmoker:setText(self.m_btnList, "9711827")
	ButtonSmoker:setText(self.m_btnReward, "9711828")
end

function DarkCivListView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DarkCivListView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DarkCivListView_ui:onClickList(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickList", pSender, event)
end

function DarkCivListView_ui:onClickReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReward", pSender, event)
end

function DarkCivListView_ui:initTableView()
	TableViewSmoker:createView(self, "TableViewList", "game.darkCivilization.DarkCivListCell", 1, 4, "DarkCivListCell")
end

function DarkCivListView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DarkCivListView_ui

