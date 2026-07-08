----------------------------
-- Author: Elex
-- Date: 2026-01-22 Thursday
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
local SBFSkyMainView_ui = class("SBFSkyMainView_ui")

--#ui propertys


--#function
function SBFSkyMainView_ui:create(owner, viewType, paramTable)
	local ret = SBFSkyMainView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SBFSkyMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SBFSkyMainView_ui:initLang()
	LabelSmoker:setText(self.m_shopLab, "9440073")
	LabelSmoker:setText(self.m_battleChangeLab, "360416")
end

function SBFSkyMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SBFSkyMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SBFSkyMainView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function SBFSkyMainView_ui:onReturnButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReturnButtonClick", pSender, event)
end

function SBFSkyMainView_ui:onHelpClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpClick", pSender, event)
end

function SBFSkyMainView_ui:onCampSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCampSelect", pSender, event)
end

function SBFSkyMainView_ui:onStageClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onStageClick", pSender, event)
end

function SBFSkyMainView_ui:onBattleRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBattleRankClick", pSender, event)
end

function SBFSkyMainView_ui:onCampRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCampRankClick", pSender, event)
end

function SBFSkyMainView_ui:onCampClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCampClick", pSender, event)
end

function SBFSkyMainView_ui:onShopClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onShopClick", pSender, event)
end

function SBFSkyMainView_ui:onBattleChangeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBattleChangeClick", pSender, event)
end

return SBFSkyMainView_ui

