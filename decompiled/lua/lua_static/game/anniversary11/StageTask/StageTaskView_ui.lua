----------------------------
-- Author: Elex
-- Date: 2026-01-14 Wednesday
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
local StageTaskView_ui = class("StageTaskView_ui")

--#ui propertys


--#function
function StageTaskView_ui:create(owner, viewType, paramTable)
	local ret = StageTaskView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("StageTaskView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function StageTaskView_ui:initLang()
	LabelSmoker:setText(self.m_rankTxt, "52095511")
	LabelSmoker:setText(self.m_sorceDesc, "133105")
	LabelSmoker:setText(self.m_timeTxt, "53119890")
end

function StageTaskView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StageTaskView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function StageTaskView_ui:onClickReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReward", pSender, event)
end

function StageTaskView_ui:onClickMethod(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMethod", pSender, event)
end

function StageTaskView_ui:onClickRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRank", pSender, event)
end

function StageTaskView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function StageTaskView_ui:initTableView()
	TableViewSmoker:createView(self, "m_contentTable", "game.anniversary11.StageTask.StageTaskCell", 1, 4, "StageTaskCell")
end

function StageTaskView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return StageTaskView_ui

