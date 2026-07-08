----------------------------
-- Author: Elex
-- Date: 2019-12-24 Tuesday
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
local FestivalActHeroComeNode_ui = class("FestivalActHeroComeNode_ui")

--#ui propertys


--#function
function FestivalActHeroComeNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActHeroComeNode_ui.new()
	CustomUtility:LoadUi("FestivalActHeroComeNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActHeroComeNode_ui:initLang()
	LabelSmoker:setText(self.m_lb1, "670664")
	ButtonSmoker:setText(self.m_setBtn, "670662")
end

function FestivalActHeroComeNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActHeroComeNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActHeroComeNode_ui:onClickStartTask(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickStartTask", pSender, event)
end

function FestivalActHeroComeNode_ui:onClickDetailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetailBtn", pSender, event)
end

return FestivalActHeroComeNode_ui

