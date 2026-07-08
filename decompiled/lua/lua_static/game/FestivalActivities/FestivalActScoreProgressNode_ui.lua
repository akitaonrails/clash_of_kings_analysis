----------------------------
-- Author: Elex
-- Date: 2020-02-11 Tuesday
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
local FestivalActScoreProgressNode_ui = class("FestivalActScoreProgressNode_ui")

--#ui propertys


--#function
function FestivalActScoreProgressNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActScoreProgressNode_ui.new()
	CustomUtility:LoadUi("FestivalActScoreProgressNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActScoreProgressNode_ui:initLang()
	LabelSmoker:setText(self.m_lb1, "146124")
	ButtonSmoker:setText(self.m_btnGo, "176037")
end

function FestivalActScoreProgressNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActScoreProgressNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActScoreProgressNode_ui:onClickBtnGo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGo", pSender, event)
end

function FestivalActScoreProgressNode_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function FestivalActScoreProgressNode_ui:onClickBtnDesc(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDesc", pSender, event)
end

return FestivalActScoreProgressNode_ui

