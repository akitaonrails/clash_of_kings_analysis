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
local SBFBattlleRankView_ui = class("SBFBattlleRankView_ui")

--#ui propertys


--#function
function SBFBattlleRankView_ui:create(owner, viewType, paramTable)
	local ret = SBFBattlleRankView_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SBFBattleRankView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFBattlleRankView_ui:initLang()
end

function SBFBattlleRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFBattlleRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFBattlleRankView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function SBFBattlleRankView_ui:onReturnButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnButtonClick", pSender, event)
end

function SBFBattlleRankView_ui:onHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClick", pSender, event)
end

function SBFBattlleRankView_ui:onRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankClick", pSender, event)
end

function SBFBattlleRankView_ui:onRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankClick", pSender, event)
end

function SBFBattlleRankView_ui:onRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankClick", pSender, event)
end

function SBFBattlleRankView_ui:onRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankClick", pSender, event)
end

function SBFBattlleRankView_ui:onRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankClick", pSender, event)
end

function SBFBattlleRankView_ui:onTabClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick", pSender, event)
end

function SBFBattlleRankView_ui:onTabClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick", pSender, event)
end

return SBFBattlleRankView_ui

