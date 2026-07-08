----------------------------
-- Author: Elex
-- Date: 2017-08-07 Monday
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
local NewRecallActivityView_ui = class("NewRecallActivityView_ui")

--#ui propertys


--#function
function NewRecallActivityView_ui:create(owner, viewType)
	local ret = NewRecallActivityView_ui.new()
	CustomUtility:DoRes(500, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("NewRecallActivityView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then		owner:initTableViewByOwner()
	else		ret:initTableView()	end	return ret
end

function NewRecallActivityView_ui:initLang()
end

function NewRecallActivityView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewRecallActivityView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewRecallActivityView_ui:onOkButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkButtonClick", pSender, event)
end

function NewRecallActivityView_ui:onRewardButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButtonClick", pSender, event)
end

function NewRecallActivityView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function NewRecallActivityView_ui:onHelpButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpButtonClick", pSender, event)
end

function NewRecallActivityView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.NewRecall.NewRecallActivityCell", 1, 10, "NewRecallActivityCell")
end

function NewRecallActivityView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NewRecallActivityView_ui

