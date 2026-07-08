----------------------------
-- Author: Elex
-- Date: 2026-06-23 Tuesday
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
local StageTaskNARankView_ui = class("StageTaskNARankView_ui")

--#ui propertys


--#function
function StageTaskNARankView_ui:create(owner, viewType, paramTable)
	local ret = StageTaskNARankView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("StageTaskNARankView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function StageTaskNARankView_ui:initLang()
	LabelSmoker:setText(self.m_lbTitleName, "175215")
	LabelSmoker:setText(self.m_lbTitleScore, "133114")
	LabelSmoker:setText(self.m_lbTitleIndex, "173331")
	LabelSmoker:setText(self.m_lbListTip, "170042")
	LabelSmoker:setText(self.m_titleTxt, "160694")
	ButtonSmoker:setText(self.m_pageBtn1, "105839")
	ButtonSmoker:setText(self.m_pageBtn2, "105840")
end

function StageTaskNARankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StageTaskNARankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function StageTaskNARankView_ui:onClickPage(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage", pSender, event)
end

function StageTaskNARankView_ui:onClickPage(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage", pSender, event)
end

function StageTaskNARankView_ui:onClickReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReward", pSender, event)
end

function StageTaskNARankView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function StageTaskNARankView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function StageTaskNARankView_ui:onClickHead(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHead", pSender, event)
end

return StageTaskNARankView_ui

