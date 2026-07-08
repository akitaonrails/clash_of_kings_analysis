----------------------------
-- Author: Elex
-- Date: 2019-09-24 Tuesday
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
local MagicLuckDrawRewardView_ui = class("MagicLuckDrawRewardView_ui")

--#ui propertys


--#function
function MagicLuckDrawRewardView_ui:create(owner, viewType, paramTable)
	local ret = MagicLuckDrawRewardView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("MagicLuckDrawRewardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MagicLuckDrawRewardView_ui:initLang()
	LabelSmoker:setText(self.m_free, "103672")
	ButtonSmoker:setText(self.m_okBtn, "101274")
end

function MagicLuckDrawRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MagicLuckDrawRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MagicLuckDrawRewardView_ui:onClickBtnDraw(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDraw", pSender, event)
end

function MagicLuckDrawRewardView_ui:onClickBtnOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOK", pSender, event)
end

return MagicLuckDrawRewardView_ui

