----------------------------
-- Author: Elex
-- Date: 2021-12-13 Monday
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
local EventCenterView_ui = class("EventCenterView_ui")

--#ui propertys


--#function
function EventCenterView_ui:create(owner, viewType, paramTable)
	local ret = EventCenterView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("EventCenterView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function EventCenterView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF6, "9201386")
end

function EventCenterView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EventCenterView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EventCenterView_ui:onClickGloryButton(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGloryButton", pSender, event)
end

function EventCenterView_ui:onClickGetReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetReward", pSender, event)
end

function EventCenterView_ui:onOpenAct(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOpenAct", pSender, event)
end

return EventCenterView_ui

