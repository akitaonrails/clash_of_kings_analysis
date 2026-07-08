----------------------------
-- Author: Elex
-- Date: 2020-05-09 Saturday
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
local FestivalActivitiesDiceView_ui = class("FestivalActivitiesDiceView_ui")

--#ui propertys


--#function
function FestivalActivitiesDiceView_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesDiceView_ui.new()
	CustomUtility:LoadUi("FestivalActivitiesDiceView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActivitiesDiceView_ui:initLang()
	ButtonSmoker:setText(self.m_throwBtn, "670857")
end

function FestivalActivitiesDiceView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesDiceView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesDiceView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function FestivalActivitiesDiceView_ui:onClickthrow(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickthrow", pSender, event)
end

function FestivalActivitiesDiceView_ui:onClickBuyBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBuyBtn", pSender, event)
end

return FestivalActivitiesDiceView_ui

