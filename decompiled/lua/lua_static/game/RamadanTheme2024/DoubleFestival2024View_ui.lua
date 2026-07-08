----------------------------
-- Author: Elex
-- Date: 2025-03-10 Monday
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
local DoubleFestival2024View_ui = class("DoubleFestival2024View_ui")

--#ui propertys


--#function
function DoubleFestival2024View_ui:create(owner, viewType, paramTable)
	local ret = DoubleFestival2024View_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DoubleFestival2024View.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DoubleFestival2024View_ui:initLang()
	LabelSmoker:setText(self.m_lb111, "52665651")
end

function DoubleFestival2024View_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DoubleFestival2024View_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DoubleFestival2024View_ui:onClickBtnJump(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnJump", pSender, event)
end

function DoubleFestival2024View_ui:onClickBtnJump(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnJump", pSender, event)
end

function DoubleFestival2024View_ui:onClickBtnJump(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnJump", pSender, event)
end

function DoubleFestival2024View_ui:onClickBtnJump(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnJump", pSender, event)
end

function DoubleFestival2024View_ui:onClickPlay(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPlay", pSender, event)
end

function DoubleFestival2024View_ui:onClickPlayerTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPlayerTip", pSender, event)
end

function DoubleFestival2024View_ui:onClickBtnJump(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnJump", pSender, event)
end

function DoubleFestival2024View_ui:onClickBtnReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnReward", pSender, event)
end

function DoubleFestival2024View_ui:onClickMoreItem(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMoreItem", pSender, event)
end

function DoubleFestival2024View_ui:onckickBtn11(pSender, event)
	ButtonSmoker:forwardFunction(self, "onckickBtn11", pSender, event)
end

function DoubleFestival2024View_ui:onClickHelp(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelp", pSender, event)
end

function DoubleFestival2024View_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

return DoubleFestival2024View_ui

