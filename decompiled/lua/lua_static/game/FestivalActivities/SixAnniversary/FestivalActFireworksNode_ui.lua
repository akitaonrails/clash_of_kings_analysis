----------------------------
-- Author: Elex
-- Date: 2020-07-20 Monday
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
local FestivalActFireworksNode_ui = class("FestivalActFireworksNode_ui")

--#ui propertys


--#function
function FestivalActFireworksNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActFireworksNode_ui.new()
	CustomUtility:LoadUi("FestivalActFireworksNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActFireworksNode_ui:initLang()
	ButtonSmoker:setText(self.m_btn1, "670974")
end

function FestivalActFireworksNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActFireworksNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActFireworksNode_ui:onClickRankBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRankBtn", pSender, event)
end

function FestivalActFireworksNode_ui:onClickFreeBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFreeBtn", pSender, event)
end

function FestivalActFireworksNode_ui:onClickRewardPool(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRewardPool", pSender, event)
end

function FestivalActFireworksNode_ui:onClickFireBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFireBtn", pSender, event)
end

function FestivalActFireworksNode_ui:onClickDetailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetailBtn", pSender, event)
end

return FestivalActFireworksNode_ui

