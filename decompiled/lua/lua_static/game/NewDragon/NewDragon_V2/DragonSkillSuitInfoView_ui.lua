----------------------------
-- Author: Elex
-- Date: 2025-06-23 Monday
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
local DragonSkillSuitInfoView_ui = class("DragonSkillSuitInfoView_ui")

--#ui propertys


--#function
function DragonSkillSuitInfoView_ui:create(owner, viewType, paramTable)
	local ret = DragonSkillSuitInfoView_ui.new()
	CustomUtility:LoadUi("DragonSkillSuitInfoView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonSkillSuitInfoView_ui:initLang()
end

function DragonSkillSuitInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonSkillSuitInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonSkillSuitInfoView_ui:initTableView()
	TableViewSmoker:createView(self, "m_effectTable", "game.NewDragon.NewDragon_V2.DragonSkillSuitInfoCell", 1, 1, "DragonSkillSuitInfoCell")
end

function DragonSkillSuitInfoView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonSkillSuitInfoView_ui

