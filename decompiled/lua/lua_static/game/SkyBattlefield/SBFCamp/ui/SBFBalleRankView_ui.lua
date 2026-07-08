----------------------------
-- Author: Elex
-- Date: 2024-03-01 Friday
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
local SBFBalleRankView_ui = class("SBFBalleRankView_ui")

--#ui propertys


--#function
function SBFBalleRankView_ui:create(owner, viewType, paramTable)
	local ret = SBFBalleRankView_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SBFBattleRankView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFBalleRankView_ui:initLang()
end

function SBFBalleRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFBalleRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFBalleRankView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function SBFBalleRankView_ui:onReturnButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnButtonClick", pSender, event)
end

function SBFBalleRankView_ui:onRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankClick", pSender, event)
end

function SBFBalleRankView_ui:onRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankClick", pSender, event)
end

function SBFBalleRankView_ui:onRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankClick", pSender, event)
end

function SBFBalleRankView_ui:onRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankClick", pSender, event)
end

function SBFBalleRankView_ui:onRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankClick", pSender, event)
end

function SBFBalleRankView_ui:onRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardClick", pSender, event)
end

function SBFBalleRankView_ui:onTabClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick", pSender, event)
end

return SBFBalleRankView_ui

