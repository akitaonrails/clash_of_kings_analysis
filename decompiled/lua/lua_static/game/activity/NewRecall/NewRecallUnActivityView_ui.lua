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
local NewRecallUnActivityView_ui = class("NewRecallUnActivityView_ui")

--#ui propertys


--#function
function NewRecallUnActivityView_ui:create(owner, viewType)
	local ret = NewRecallUnActivityView_ui.new()
	CustomUtility:DoRes(500, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("NewRecallUnActivityView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then		owner:initTableViewByOwner()
	else		ret:initTableView()	end	return ret
end

function NewRecallUnActivityView_ui:initLang()
end

function NewRecallUnActivityView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewRecallUnActivityView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewRecallUnActivityView_ui:onInfoTag1Button(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInfoTag1Button", pSender, event)
end

function NewRecallUnActivityView_ui:onInfoTag2Button(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInfoTag2Button", pSender, event)
end

function NewRecallUnActivityView_ui:onInfoTag3Button(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInfoTag3Button", pSender, event)
end

function NewRecallUnActivityView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function NewRecallUnActivityView_ui:onHelpButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpButtonClick", pSender, event)
end

function NewRecallUnActivityView_ui:onTag1ButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTag1ButtonClick", pSender, event)
end

function NewRecallUnActivityView_ui:onTag2ButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTag2ButtonClick", pSender, event)
end

function NewRecallUnActivityView_ui:initTableView()
	TableViewSmoker:createView(self, "m_aListTableView", "game.activity.NewRecall.NewRecallUnActivityCell", 1, 5, "NewRecallUnActivityCell")
	TableViewSmoker:createView(self, "m_tListTableView", "game.activity.NewRecall.NewRecallUnActivityCell", 1, 5, "NewRecallUnActivityCell")
end

function NewRecallUnActivityView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NewRecallUnActivityView_ui

