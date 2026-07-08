----------------------------
-- Author: Elex
-- Date: 2020-10-29 Thursday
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
local DragonSoulTreasureSkillView_ui = class("DragonSoulTreasureSkillView_ui")

--#ui propertys


--#function
function DragonSoulTreasureSkillView_ui:create(owner, viewType, paramTable)
	local ret = DragonSoulTreasureSkillView_ui.new()
	CustomUtility:LoadUi("DragonSoulTreasureSkillView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonSoulTreasureSkillView_ui:initLang()
	ButtonSmoker:setText(self.m_pageBtn1, "128000")
	ButtonSmoker:setText(self.m_pageBtn2, "128001")
	ButtonSmoker:setText(self.m_pageBtn3, "128002")
end

function DragonSoulTreasureSkillView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonSoulTreasureSkillView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonSoulTreasureSkillView_ui:onClickPage1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage1", pSender, event)
end

function DragonSoulTreasureSkillView_ui:onClickPage2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage2", pSender, event)
end

function DragonSoulTreasureSkillView_ui:onClickPage3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage3", pSender, event)
end

function DragonSoulTreasureSkillView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableview", "game.NewDragon.NewDragon_V2.DragonSoulTreasureSkillCell", 1, 10, "DragonSoulTreasureSkilCell")
end

function DragonSoulTreasureSkillView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonSoulTreasureSkillView_ui

