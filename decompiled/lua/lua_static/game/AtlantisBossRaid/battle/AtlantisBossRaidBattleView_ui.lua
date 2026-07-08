----------------------------
-- Author: Elex
-- Date: 2023-05-18 Thursday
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
local AtlantisBossRaidBattleView_ui = class("AtlantisBossRaidBattleView_ui")

--#ui propertys


--#function
function AtlantisBossRaidBattleView_ui:create(owner, viewType, paramTable)
	local ret = AtlantisBossRaidBattleView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("AtlantisBossRaidBattleView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AtlantisBossRaidBattleView_ui:initLang()
end

function AtlantisBossRaidBattleView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AtlantisBossRaidBattleView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AtlantisBossRaidBattleView_ui:onControlButtonExit(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButtonExit", pSender, event)
end

function AtlantisBossRaidBattleView_ui:kong1(pSender, event)
	ButtonSmoker:forwardFunction(self, "kong1", pSender, event)
end

function AtlantisBossRaidBattleView_ui:onSearchBossClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSearchBossClick", pSender, event)
end

function AtlantisBossRaidBattleView_ui:onLeaveClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeaveClick", pSender, event)
end

function AtlantisBossRaidBattleView_ui:onControlButtonSelf(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButtonSelf", pSender, event)
end

function AtlantisBossRaidBattleView_ui:kong2(pSender, event)
	ButtonSmoker:forwardFunction(self, "kong2", pSender, event)
end

function AtlantisBossRaidBattleView_ui:onControlButtonSelf(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButtonSelf", pSender, event)
end

function AtlantisBossRaidBattleView_ui:onAttackClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAttackClick", pSender, event)
end

function AtlantisBossRaidBattleView_ui:onLeaveClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeaveClick", pSender, event)
end

function AtlantisBossRaidBattleView_ui:onShowArmyNum(pSender, event)
	ButtonSmoker:forwardFunction(self, "onShowArmyNum", pSender, event)
end

function AtlantisBossRaidBattleView_ui:onShowArmyLevel(pSender, event)
	ButtonSmoker:forwardFunction(self, "onShowArmyLevel", pSender, event)
end

return AtlantisBossRaidBattleView_ui

