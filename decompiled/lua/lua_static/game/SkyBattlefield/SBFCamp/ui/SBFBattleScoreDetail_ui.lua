----------------------------
-- Author: Elex
-- Date: 2024-06-21 Friday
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
local SBFBattleScoreDetail_ui = class("SBFBattleScoreDetail_ui")

--#ui propertys


--#function
function SBFBattleScoreDetail_ui:create(owner, viewType, paramTable)
	local ret = SBFBattleScoreDetail_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SBFBattleScoreDetail.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFBattleScoreDetail_ui:initLang()
end

function SBFBattleScoreDetail_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFBattleScoreDetail_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFBattleScoreDetail_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

function SBFBattleScoreDetail_ui:onTabClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick", pSender, event)
end

function SBFBattleScoreDetail_ui:onTabClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick", pSender, event)
end

return SBFBattleScoreDetail_ui

