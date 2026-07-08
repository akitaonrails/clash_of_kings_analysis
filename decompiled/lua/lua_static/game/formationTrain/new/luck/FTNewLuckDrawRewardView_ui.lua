----------------------------
-- Author: Elex
-- Date: 2020-12-25 Friday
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
local FTNewLuckDrawRewardView_ui = class("FTNewLuckDrawRewardView_ui")

--#ui propertys


--#function
function FTNewLuckDrawRewardView_ui:create(owner, viewType, paramTable)
	local ret = FTNewLuckDrawRewardView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FTNewLuckDrawRewardView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTNewLuckDrawRewardView_ui:initLang()
	LabelSmoker:setText(self.m_lblFree, "9711906")
	ButtonSmoker:setText(self.m_okBtn, "101274")
end

function FTNewLuckDrawRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTNewLuckDrawRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTNewLuckDrawRewardView_ui:onClickBtnDraw(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDraw", pSender, event)
end

function FTNewLuckDrawRewardView_ui:onClickBtnOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOK", pSender, event)
end

return FTNewLuckDrawRewardView_ui

