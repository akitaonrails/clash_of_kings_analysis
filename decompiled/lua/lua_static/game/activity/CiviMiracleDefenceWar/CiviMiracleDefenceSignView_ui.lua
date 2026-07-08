----------------------------
-- Author: Elex
-- Date: 2020-01-02 Thursday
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
local CiviMiracleDefenceSignView_ui = class("CiviMiracleDefenceSignView_ui")

--#ui propertys


--#function
function CiviMiracleDefenceSignView_ui:create(owner, viewType, paramTable)
	local ret = CiviMiracleDefenceSignView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("CiviMiracleDefenceSignView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function CiviMiracleDefenceSignView_ui:initLang()
	LabelSmoker:setText(self.m_signBtnLabel, "103059")
	LabelSmoker:setText(self.m_tipsLabel, "10300031")
	LabelSmoker:setText(self.m_missionName, "10300030")
end

function CiviMiracleDefenceSignView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CiviMiracleDefenceSignView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CiviMiracleDefenceSignView_ui:onClickRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRight", pSender, event)
end

function CiviMiracleDefenceSignView_ui:onClickLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeft", pSender, event)
end

function CiviMiracleDefenceSignView_ui:onClickSign(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSign", pSender, event)
end

function CiviMiracleDefenceSignView_ui:initTableView()
	TableViewSmoker:createView(self, "m_missionTabView", "game.activity.CiviMiracleDefenceWar.CiviMiracleDefenceMissionCell", 1, 5, "CiviMiracleDefenceMissionCell")
	TableViewSmoker:createView(self, "m_chapterTabView", "game.activity.CiviMiracleDefenceWar.CiviMiracleDefenceChapterCell", 0, 5, "CiviMiracleDefenceChapterCell")
end

function CiviMiracleDefenceSignView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CiviMiracleDefenceSignView_ui

