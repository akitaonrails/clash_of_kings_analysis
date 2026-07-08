----------------------------
-- Author: Elex
-- Date: 2024-07-30 Tuesday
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
local SBFBattleStageIllustrate_ui = class("SBFBattleStageIllustrate_ui")

--#ui propertys


--#function
function SBFBattleStageIllustrate_ui:create(owner, viewType, paramTable)
	local ret = SBFBattleStageIllustrate_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SBFSkyBattleStageIllustrate.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFBattleStageIllustrate_ui:initLang()
end

function SBFBattleStageIllustrate_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFBattleStageIllustrate_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFBattleStageIllustrate_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

function SBFBattleStageIllustrate_ui:onClickBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn1", pSender, event)
end

function SBFBattleStageIllustrate_ui:onClickBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn2", pSender, event)
end

return SBFBattleStageIllustrate_ui

