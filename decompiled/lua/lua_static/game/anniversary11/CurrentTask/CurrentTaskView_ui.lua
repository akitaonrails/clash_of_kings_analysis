----------------------------
-- Author: Elex
-- Date: 2026-06-17 Wednesday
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
local CurrentTaskView_ui = class("CurrentTaskView_ui")

--#ui propertys


--#function
function CurrentTaskView_ui:create(owner, viewType, paramTable)
	local ret = CurrentTaskView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("CurrentTaskView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function CurrentTaskView_ui:initLang()
end

function CurrentTaskView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CurrentTaskView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CurrentTaskView_ui:onGetReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetReward", pSender, event)
end

function CurrentTaskView_ui:onGetReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetReward", pSender, event)
end

function CurrentTaskView_ui:onGetReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetReward", pSender, event)
end

function CurrentTaskView_ui:onGetReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetReward", pSender, event)
end

function CurrentTaskView_ui:onClickBlock(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBlock", pSender, event)
end

function CurrentTaskView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function CurrentTaskView_ui:initTableView()
	TableViewSmoker:createView(self, "m_contentTable", "game.anniversary11.CurrentTask.CurrentTaskCell", 1, 4, "CurrentTaskCell")
end

function CurrentTaskView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CurrentTaskView_ui

