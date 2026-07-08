----------------------------
-- Author: Elex
-- Date: 2025-04-28 Monday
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
local ActivityMapleStoryDaoCell_ui = class("ActivityMapleStoryDaoCell_ui")

--#ui propertys


--#function
function ActivityMapleStoryDaoCell_ui:create(owner, viewType, paramTable)
	local ret = ActivityMapleStoryDaoCell_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:LoadUi("ActivityMapleStoryDaoCell.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActivityMapleStoryDaoCell_ui:initLang()
end

function ActivityMapleStoryDaoCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityMapleStoryDaoCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActivityMapleStoryDaoCell_ui:onBtnTipClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnTipClick", pSender, event)
end

return ActivityMapleStoryDaoCell_ui

