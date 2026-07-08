----------------------------
-- Author: Elex
-- Date: 2022-06-27 Monday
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
local DragonTalentSkillDetailView_ui = class("DragonTalentSkillDetailView_ui")

--#ui propertys


--#function
function DragonTalentSkillDetailView_ui:create(owner, viewType, paramTable)
	local ret = DragonTalentSkillDetailView_ui.new()
	CustomUtility:LoadUi("DragonTalentSkillDetailView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonTalentSkillDetailView_ui:initLang()
end

function DragonTalentSkillDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonTalentSkillDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonTalentSkillDetailView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function DragonTalentSkillDetailView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.NewDragon.DragonTalentSkillDetailCell", 1, 20, "DragonTalentSkillDetailCell")
end

function DragonTalentSkillDetailView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonTalentSkillDetailView_ui

