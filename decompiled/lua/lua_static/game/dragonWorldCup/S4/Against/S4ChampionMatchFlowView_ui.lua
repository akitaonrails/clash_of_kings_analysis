----------------------------
-- Author: Elex
-- Date: 2021-05-11 Tuesday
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
local S4ChampionMatchFlowView_ui = class("S4ChampionMatchFlowView_ui")

--#ui propertys


--#function
function S4ChampionMatchFlowView_ui:create(owner, viewType, paramTable)
	local ret = S4ChampionMatchFlowView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonWorldCupS4ChampionMatchFlowView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function S4ChampionMatchFlowView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "52133113")
end

function S4ChampionMatchFlowView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function S4ChampionMatchFlowView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function S4ChampionMatchFlowView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function S4ChampionMatchFlowView_ui:onBtnReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnReward", pSender, event)
end

return S4ChampionMatchFlowView_ui

