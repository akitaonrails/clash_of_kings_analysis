----------------------------
-- Author: Elex
-- Date: 2017-04-26 18:20:52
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
local ActivityEverydayViewCell_ui = class("ActivityEverydayViewCell_ui")

--#ui propertys


--#function
function ActivityEverydayViewCell_ui:create(owner, viewType)
	local ret = ActivityEverydayViewCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("ActivityEverydayViewCell.ccbi", ret, owner, false, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActivityEverydayViewCell_ui:initLang()
end

function ActivityEverydayViewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityEverydayViewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActivityEverydayViewCell_ui:onEnterClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onEnterClick", pSender, event)
end

return ActivityEverydayViewCell_ui

