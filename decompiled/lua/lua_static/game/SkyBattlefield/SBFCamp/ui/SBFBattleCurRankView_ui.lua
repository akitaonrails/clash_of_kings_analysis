----------------------------
-- Author: Elex
-- Date: 2024-07-25 Thursday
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
local SBFBattleCurRankView_ui = class("SBFBattleCurRankView_ui")

--#ui propertys


--#function
function SBFBattleCurRankView_ui:create(owner, viewType, paramTable)
	local ret = SBFBattleCurRankView_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SBFBattleCurRankView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFBattleCurRankView_ui:initLang()
end

function SBFBattleCurRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFBattleCurRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFBattleCurRankView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function SBFBattleCurRankView_ui:onReturnButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnButtonClick", pSender, event)
end

function SBFBattleCurRankView_ui:onHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClick", pSender, event)
end

function SBFBattleCurRankView_ui:onDetailClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDetailClick", pSender, event)
end

function SBFBattleCurRankView_ui:onRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankClick", pSender, event)
end

function SBFBattleCurRankView_ui:onRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankClick", pSender, event)
end

function SBFBattleCurRankView_ui:onRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankClick", pSender, event)
end

function SBFBattleCurRankView_ui:onRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankClick", pSender, event)
end

function SBFBattleCurRankView_ui:onRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankClick", pSender, event)
end

function SBFBattleCurRankView_ui:onTabClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick", pSender, event)
end

function SBFBattleCurRankView_ui:onTabClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick", pSender, event)
end

return SBFBattleCurRankView_ui

