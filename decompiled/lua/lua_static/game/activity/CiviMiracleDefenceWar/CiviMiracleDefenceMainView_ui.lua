----------------------------
-- Author: Elex
-- Date: 2019-12-26 Thursday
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
local CiviMiracleDefenceMainView_ui = class("CiviMiracleDefenceMainView_ui")

--#ui propertys


--#function
function CiviMiracleDefenceMainView_ui:create(owner, viewType, paramTable)
	local ret = CiviMiracleDefenceMainView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("CiviMiracleDefenceMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CiviMiracleDefenceMainView_ui:initLang()
	LabelSmoker:setText(self.m_rewardBtnLabel, "133005")
end

function CiviMiracleDefenceMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CiviMiracleDefenceMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CiviMiracleDefenceMainView_ui:onClickDetailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetailBtn", pSender, event)
end

function CiviMiracleDefenceMainView_ui:onClickPersonalBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPersonalBtn", pSender, event)
end

function CiviMiracleDefenceMainView_ui:onClickAllianceBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAllianceBtn", pSender, event)
end

function CiviMiracleDefenceMainView_ui:onClickReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReward", pSender, event)
end

function CiviMiracleDefenceMainView_ui:onClickJoin(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickJoin", pSender, event)
end

return CiviMiracleDefenceMainView_ui

