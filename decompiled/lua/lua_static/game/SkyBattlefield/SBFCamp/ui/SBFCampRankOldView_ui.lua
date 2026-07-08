----------------------------
-- Author: Elex
-- Date: 2024-10-22 Tuesday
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
local SBFCampRankOldView_ui = class("SBFCampRankOldView_ui")

--#ui propertys


--#function
function SBFCampRankOldView_ui:create(owner, viewType, paramTable)
	local ret = SBFCampRankOldView_ui.new()
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SBFCampRankOldView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFCampRankOldView_ui:initLang()
end

function SBFCampRankOldView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFCampRankOldView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFCampRankOldView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function SBFCampRankOldView_ui:onReturnButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnButtonClick", pSender, event)
end

function SBFCampRankOldView_ui:onHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClick", pSender, event)
end

function SBFCampRankOldView_ui:onTabClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick", pSender, event)
end

function SBFCampRankOldView_ui:onTabClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTabClick", pSender, event)
end

function SBFCampRankOldView_ui:onRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardClick", pSender, event)
end

return SBFCampRankOldView_ui

