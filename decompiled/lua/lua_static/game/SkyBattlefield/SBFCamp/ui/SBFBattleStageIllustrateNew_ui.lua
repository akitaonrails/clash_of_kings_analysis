----------------------------
-- Author: Elex
-- Date: 2024-07-16 Tuesday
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
local SBFBattleStageIllustrateNew_ui = class("SBFBattleStageIllustrateNew_ui")

--#ui propertys


--#function
function SBFBattleStageIllustrateNew_ui:create(owner, viewType, paramTable)
	local ret = SBFBattleStageIllustrateNew_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SBFSkyBattleStageIllustrateNew.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFBattleStageIllustrateNew_ui:initLang()
end

function SBFBattleStageIllustrateNew_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFBattleStageIllustrateNew_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFBattleStageIllustrateNew_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

function SBFBattleStageIllustrateNew_ui:onClickBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn1", pSender, event)
end

function SBFBattleStageIllustrateNew_ui:onClickBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn2", pSender, event)
end

return SBFBattleStageIllustrateNew_ui

