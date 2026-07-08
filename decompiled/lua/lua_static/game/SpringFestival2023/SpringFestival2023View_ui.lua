----------------------------
-- Author: Elex
-- Date: 2026-01-30 Friday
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
local SpringFestival2023View_ui = class("SpringFestival2023View_ui")

--#ui propertys


--#function
function SpringFestival2023View_ui:create(owner, viewType, paramTable)
	local ret = SpringFestival2023View_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SpringFestival2023View.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SpringFestival2023View_ui:initLang()
	LabelSmoker:setText(self.m_lb111, "52665651")
end

function SpringFestival2023View_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SpringFestival2023View_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SpringFestival2023View_ui:onClickPlayerTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPlayerTip", pSender, event)
end

function SpringFestival2023View_ui:onClickBtnJump(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnJump", pSender, event)
end

function SpringFestival2023View_ui:onClickBtnJump(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnJump", pSender, event)
end

function SpringFestival2023View_ui:onClickBtnJump(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnJump", pSender, event)
end

function SpringFestival2023View_ui:onClickPlay(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPlay", pSender, event)
end

function SpringFestival2023View_ui:onClickBtnReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnReward", pSender, event)
end

function SpringFestival2023View_ui:onClickMoreItem(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMoreItem", pSender, event)
end

function SpringFestival2023View_ui:onckickBtn11(pSender, event)
	ButtonSmoker:forwardFunction(self, "onckickBtn11", pSender, event)
end

function SpringFestival2023View_ui:onBtnDailyRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnDailyRewardClick", pSender, event)
end

function SpringFestival2023View_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function SpringFestival2023View_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

return SpringFestival2023View_ui

