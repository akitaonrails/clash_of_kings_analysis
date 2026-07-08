----------------------------
-- Author: Elex
-- Date: 2026-05-27 Wednesday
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
local MonsterTilePopView_ui = class("MonsterTilePopView_ui")

--#ui propertys


--#function
function MonsterTilePopView_ui:create(owner, viewType, paramTable)
	local ret = MonsterTilePopView_ui.new()
	CustomUtility:DoRes(305, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("MonsterTilePopView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MonsterTilePopView_ui:initLang()
	LabelSmoker:setText(self.m_lblReward1, "102139")
	LabelSmoker:setText(self.m_lblReward2, "53110186")
end

function MonsterTilePopView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MonsterTilePopView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MonsterTilePopView_ui:onShareClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onShareClick", pSender, event)
end

function MonsterTilePopView_ui:onFavoriteClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onFavoriteClick", pSender, event)
end

function MonsterTilePopView_ui:onClickAdd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAdd", pSender, event)
end

function MonsterTilePopView_ui:onClickRewardRate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRewardRate", pSender, event)
end

function MonsterTilePopView_ui:onClickRewardRate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRewardRate", pSender, event)
end

function MonsterTilePopView_ui:onAddAttackTime(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddAttackTime", pSender, event)
end

function MonsterTilePopView_ui:onAttackButton(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAttackButton", pSender, event)
end

return MonsterTilePopView_ui

