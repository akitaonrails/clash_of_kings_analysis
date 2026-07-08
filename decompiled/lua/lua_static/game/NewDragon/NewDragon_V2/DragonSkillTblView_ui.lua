----------------------------
-- Author: Elex
-- Date: 2025-06-05 Thursday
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
local DragonSkillTblView_ui = class("DragonSkillTblView_ui")

--#ui propertys


--#function
function DragonSkillTblView_ui:create(owner, viewType, paramTable)
	local ret = DragonSkillTblView_ui.new()
	CustomUtility:LoadUi("DragonSkillTblView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonSkillTblView_ui:initLang()
end

function DragonSkillTblView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonSkillTblView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonSkillTblView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function DragonSkillTblView_ui:onClickSkillList(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSkillList", pSender, event)
end

function DragonSkillTblView_ui:initTableView()
	TableViewSmoker:createView(self, "m_suitTable", "game.NewDragon.NewDragon_V2.DragonSkillSuitNode", 0, 7, "DragonSkillSuitNode")
	TableViewSmoker:createView(self, "m_skillTable", "game.NewDragon.NewDragon_V2.DragonSkillTblCell", 1, 3, "DragonSkillTblCell")
end

function DragonSkillTblView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonSkillTblView_ui

