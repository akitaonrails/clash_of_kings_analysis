----------------------------
-- Author: Elex
-- Date: 2018-07-11 Wednesday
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
local CiviMiracleSkillNode_ui = class("CiviMiracleSkillNode_ui")

--#ui propertys


--#function
function CiviMiracleSkillNode_ui:create(owner, viewType, paramTable)
	local ret = CiviMiracleSkillNode_ui.new()
	CustomUtility:LoadUi("CiviMiracleSkillNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function CiviMiracleSkillNode_ui:initLang()
end

function CiviMiracleSkillNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CiviMiracleSkillNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CiviMiracleSkillNode_ui:onLeftButton1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeftButton1Click", pSender, event)
end

function CiviMiracleSkillNode_ui:onRightButton1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRightButton1Click", pSender, event)
end

function CiviMiracleSkillNode_ui:onUseButton1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseButton1Click", pSender, event)
end

function CiviMiracleSkillNode_ui:onLeftButton2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeftButton2Click", pSender, event)
end

function CiviMiracleSkillNode_ui:onRightButton2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRightButton2Click", pSender, event)
end

function CiviMiracleSkillNode_ui:onUseButton2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUseButton2Click", pSender, event)
end

function CiviMiracleSkillNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView1", "game.allianceTerritory.civiMiracle.CiviMiracleSkillCell", 0, 5, "CiviMiracleSkillCell")
	TableViewSmoker:createView(self, "m_listTableView2", "game.allianceTerritory.civiMiracle.CiviMiracleSkillCell", 0, 5, "CiviMiracleSkillCell")
end

function CiviMiracleSkillNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CiviMiracleSkillNode_ui

