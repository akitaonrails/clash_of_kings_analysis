----------------------------
-- Author: Elex
-- Date: 2024-08-15 Thursday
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
local SBFBattleStageIllustrateDaily_ui = class("SBFBattleStageIllustrateDaily_ui")

--#ui propertys


--#function
function SBFBattleStageIllustrateDaily_ui:create(owner, viewType, paramTable)
	local ret = SBFBattleStageIllustrateDaily_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SBFBattleStageIllustrateDaily.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFBattleStageIllustrateDaily_ui:initLang()
end

function SBFBattleStageIllustrateDaily_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFBattleStageIllustrateDaily_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFBattleStageIllustrateDaily_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

function SBFBattleStageIllustrateDaily_ui:onRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankClick", pSender, event)
end

function SBFBattleStageIllustrateDaily_ui:onRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankClick", pSender, event)
end

function SBFBattleStageIllustrateDaily_ui:onRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankClick", pSender, event)
end

function SBFBattleStageIllustrateDaily_ui:onRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankClick", pSender, event)
end

return SBFBattleStageIllustrateDaily_ui

