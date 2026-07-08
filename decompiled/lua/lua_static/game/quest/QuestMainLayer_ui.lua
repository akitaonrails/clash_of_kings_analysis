----------------------------
-- Author: Elex
-- Date: 2019-08-06 Tuesday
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
local QuestMainLayer_ui = class("QuestMainLayer_ui")

--#ui propertys


--#function
function QuestMainLayer_ui:create(owner, viewType, paramTable)
	local ret = QuestMainLayer_ui.new()
	CustomUtility:DoRes(101, true)
	CustomUtility:LoadUi("QuestMainLayer.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function QuestMainLayer_ui:initLang()
	LabelSmoker:setText(self.m_tab_title1, "221100")
	LabelSmoker:setText(self.m_tab_title2, "221101")
end

function QuestMainLayer_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QuestMainLayer_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QuestMainLayer_ui:onRewardBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardBtnClick", pSender, event)
end

function QuestMainLayer_ui:onClickStageBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickStageBtn", pSender, event)
end

return QuestMainLayer_ui

