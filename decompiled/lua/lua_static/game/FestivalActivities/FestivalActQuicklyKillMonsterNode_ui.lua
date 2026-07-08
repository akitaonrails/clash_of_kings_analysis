----------------------------
-- Author: Elex
-- Date: 2019-12-18 Wednesday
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
local FestivalActQuicklyKillMonsterNode_ui = class("FestivalActQuicklyKillMonsterNode_ui")

--#ui propertys


--#function
function FestivalActQuicklyKillMonsterNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActQuicklyKillMonsterNode_ui.new()
	CustomUtility:DoRes(101, true)
	CustomUtility:DoRes(519, true)
	CustomUtility:LoadUi("FestivalActQuicklyKillMonsterNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActQuicklyKillMonsterNode_ui:initLang()
	LabelSmoker:setText(self.m_lbText1, "681506")
	LabelSmoker:setText(self.m_lbGetRewad, "4249602")
	ButtonSmoker:setText(self.m_btn2, "138113")
end

function FestivalActQuicklyKillMonsterNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActQuicklyKillMonsterNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActQuicklyKillMonsterNode_ui:onClickGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGo", pSender, event)
end

function FestivalActQuicklyKillMonsterNode_ui:onClickDetailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetailBtn", pSender, event)
end

function FestivalActQuicklyKillMonsterNode_ui:onClickGetBoxBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetBoxBtn", pSender, event)
end

return FestivalActQuicklyKillMonsterNode_ui

