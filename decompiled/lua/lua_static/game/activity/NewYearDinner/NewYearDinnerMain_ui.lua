----------------------------
-- Author: Elex
-- Date: 2026-01-07 Wednesday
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
local NewYearDinnerMain_ui = class("NewYearDinnerMain_ui")

--#ui propertys


--#function
function NewYearDinnerMain_ui:create(owner, viewType, paramTable)
	local ret = NewYearDinnerMain_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("NewYearDinnerMain.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NewYearDinnerMain_ui:initLang()
end

function NewYearDinnerMain_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewYearDinnerMain_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewYearDinnerMain_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

function NewYearDinnerMain_ui:onClickReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReward", pSender, event)
end

function NewYearDinnerMain_ui:onClickDonate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDonate", pSender, event)
end

function NewYearDinnerMain_ui:onClickEat(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickEat", pSender, event)
end

function NewYearDinnerMain_ui:onClickFAQ(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFAQ", pSender, event)
end

return NewYearDinnerMain_ui

