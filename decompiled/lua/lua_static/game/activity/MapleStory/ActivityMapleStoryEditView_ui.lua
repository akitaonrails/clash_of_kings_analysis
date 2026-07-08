----------------------------
-- Author: Elex
-- Date: 2026-02-04 Wednesday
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
local ActivityMapleStoryEditView_ui = class("ActivityMapleStoryEditView_ui")

--#ui propertys


--#function
function ActivityMapleStoryEditView_ui:create(owner, viewType, paramTable)
	local ret = ActivityMapleStoryEditView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("ActivityMapleStoryEditView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ActivityMapleStoryEditView_ui:initLang()
end

function ActivityMapleStoryEditView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityMapleStoryEditView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActivityMapleStoryEditView_ui:onBtnHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnHelpClick", pSender, event)
end

function ActivityMapleStoryEditView_ui:onBtnTipsClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnTipsClick", pSender, event)
end

function ActivityMapleStoryEditView_ui:onBtnFlipClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnFlipClick", pSender, event)
end

function ActivityMapleStoryEditView_ui:onBtnAutoClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnAutoClick", pSender, event)
end

function ActivityMapleStoryEditView_ui:onBtnUseClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnUseClick", pSender, event)
end

function ActivityMapleStoryEditView_ui:onSelecClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelecClick", pSender, event)
end

function ActivityMapleStoryEditView_ui:onBtnAttClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnAttClick", pSender, event)
end

function ActivityMapleStoryEditView_ui:onBtnBookClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnBookClick", pSender, event)
end

function ActivityMapleStoryEditView_ui:onBtnAddClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnAddClick", pSender, event)
end

function ActivityMapleStoryEditView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.activity.MapleStory.ActivityMapleStoryEditAttCell", 1, 0, "ActivityMapleStoryEditAttCell")
end

function ActivityMapleStoryEditView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ActivityMapleStoryEditView_ui

