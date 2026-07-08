----------------------------
-- Author: Elex
-- Date: 2019-11-29 Friday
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
local FestivalActCakeWarNode_ui = class("FestivalActCakeWarNode_ui")

--#ui propertys


--#function
function FestivalActCakeWarNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActCakeWarNode_ui.new()
	CustomUtility:LoadUi("FestivalActCakeWarNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActCakeWarNode_ui:initLang()
	LabelSmoker:setText(self.m_tips, "650288")
	ButtonSmoker:setText(self.m_btnEatCake, "650291")
end

function FestivalActCakeWarNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActCakeWarNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActCakeWarNode_ui:onClickDetailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetailBtn", pSender, event)
end

function FestivalActCakeWarNode_ui:onClickEatCakeBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEatCakeBtn", pSender, event)
end

return FestivalActCakeWarNode_ui

