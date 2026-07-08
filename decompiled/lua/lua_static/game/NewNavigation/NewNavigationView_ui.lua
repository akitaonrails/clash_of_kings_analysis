----------------------------
-- Author: Elex
-- Date: 2025-09-15 Monday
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
local NewNavigationView_ui = class("NewNavigationView_ui")

--#ui propertys


--#function
function NewNavigationView_ui:create(owner, viewType, paramTable)
	local ret = NewNavigationView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NewNavigationView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function NewNavigationView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "113213")
	LabelSmoker:setText(self.m_lblSpeedTimes1, "52226940")
	ButtonSmoker:setText(self.m_btnOneReward, "52247734")
	ButtonSmoker:setText(self.m_btnOneSend, "52247733")
end

function NewNavigationView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewNavigationView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewNavigationView_ui:onClickFAQ(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFAQ", pSender, event)
end

function NewNavigationView_ui:onClickReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReward", pSender, event)
end

function NewNavigationView_ui:onClickSend(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSend", pSender, event)
end

function NewNavigationView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.NewNavigation.NewNavigationCell", 1, 10, "NewNavigationCell")
end

function NewNavigationView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NewNavigationView_ui

