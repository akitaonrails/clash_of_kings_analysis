----------------------------
-- Author: Elex
-- Date: 2026-02-09 Monday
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
local RewardRateView_ui = class("RewardRateView_ui")

--#ui propertys


--#function
function RewardRateView_ui:create(owner, viewType, paramTable)
	local ret = RewardRateView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("RewardRateView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function RewardRateView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "138572")
end

function RewardRateView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RewardRateView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RewardRateView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

return RewardRateView_ui

