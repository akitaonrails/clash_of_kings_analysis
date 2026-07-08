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
local S4ChampionAreaView_ui = class("S4ChampionAreaView_ui")

--#ui propertys


--#function
function S4ChampionAreaView_ui:create(owner, viewType, paramTable)
	local ret = S4ChampionAreaView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonWorldCupS4ChampionAreaView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function S4ChampionAreaView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "52133113")
	ButtonSmoker:setText(self.m_btnWin, "10200402")
	ButtonSmoker:setText(self.m_btnLose, "10200403")
end

function S4ChampionAreaView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function S4ChampionAreaView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function S4ChampionAreaView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function S4ChampionAreaView_ui:onBtnReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnReward", pSender, event)
end

function S4ChampionAreaView_ui:onClickWinBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickWinBtn", pSender, event)
end

function S4ChampionAreaView_ui:onClickLoseBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLoseBtn", pSender, event)
end

return S4ChampionAreaView_ui

