----------------------------
-- Author: Elex
-- Date: 2022-04-01 Friday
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
local ActivityNewsView_ui = class("ActivityNewsView_ui")

--#ui propertys


--#function
function ActivityNewsView_ui:create(owner, viewType, paramTable)
	local ret = ActivityNewsView_ui.new()
	CustomUtility:DoRes(4, true)
	CustomUtility:LoadUi("ActivityNewsView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ActivityNewsView_ui:initLang()
end

function ActivityNewsView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityNewsView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActivityNewsView_ui:onClickRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRight", pSender, event)
end

function ActivityNewsView_ui:onClickLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeft", pSender, event)
end

function ActivityNewsView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function ActivityNewsView_ui:onClickGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGo", pSender, event)
end

return ActivityNewsView_ui

