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
local StageTaskRewardView_ui = class("StageTaskRewardView_ui")

--#ui propertys


--#function
function StageTaskRewardView_ui:create(owner, viewType, paramTable)
	local ret = StageTaskRewardView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("StageTaskRewardView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function StageTaskRewardView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "350405")
	LabelSmoker:setText(self.m_pLabelTTF67, "170008")
	LabelSmoker:setText(self.m_pLabelTTF68, "102139")
	LabelSmoker:setText(self.m_rankDesc, "175426")
	LabelSmoker:setText(self.m_lbTip, "101275")
	ButtonSmoker:setText(self.m_pageBtn1, "105839")
	ButtonSmoker:setText(self.m_pageBtn2, "105840")
end

function StageTaskRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StageTaskRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function StageTaskRewardView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function StageTaskRewardView_ui:onClickPage(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage", pSender, event)
end

function StageTaskRewardView_ui:onClickPage(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage", pSender, event)
end

function StageTaskRewardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_contentTable", "game.anniversary11.StageTask.StageTaskRewardCell", 1, 10, "StageTaskRewardCell")
end

function StageTaskRewardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return StageTaskRewardView_ui

