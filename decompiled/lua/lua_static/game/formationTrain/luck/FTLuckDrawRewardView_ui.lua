----------------------------
-- Author: Elex
-- Date: 2020-06-10 Wednesday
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
local FTLuckDrawRewardView_ui = class("FTLuckDrawRewardView_ui")

--#ui propertys


--#function
function FTLuckDrawRewardView_ui:create(owner, viewType, paramTable)
	local ret = FTLuckDrawRewardView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FTLuckDrawRewardView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FTLuckDrawRewardView_ui:initLang()
	LabelSmoker:setText(self.m_lblFree, "9711906")
	ButtonSmoker:setText(self.m_okBtn, "101274")
end

function FTLuckDrawRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTLuckDrawRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTLuckDrawRewardView_ui:onClickBtnDraw(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDraw", pSender, event)
end

function FTLuckDrawRewardView_ui:onClickBtnOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOK", pSender, event)
end

return FTLuckDrawRewardView_ui

