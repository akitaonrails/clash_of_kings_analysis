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
local DragonSkillList_New_ui = class("DragonSkillList_New_ui")

--#ui propertys


--#function
function DragonSkillList_New_ui:create(owner, viewType, paramTable)
	local ret = DragonSkillList_New_ui.new()
	CustomUtility:LoadUi("DragonSkillList_New.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonSkillList_New_ui:initLang()
	ButtonSmoker:setText(self.m_pageBtn1, "128000")
	ButtonSmoker:setText(self.m_pageBtn2, "128001")
	ButtonSmoker:setText(self.m_pageBtn3, "128002")
end

function DragonSkillList_New_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonSkillList_New_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonSkillList_New_ui:onClickPage1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage1", pSender, event)
end

function DragonSkillList_New_ui:onClickPage2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage2", pSender, event)
end

function DragonSkillList_New_ui:onClickPage3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage3", pSender, event)
end

function DragonSkillList_New_ui:initTableView()
	TableViewSmoker:createView(self, "m_skillTbl", "game.NewDragon.DragonSkillListCell_New", 1, 10, "DragonSkillListCell_New")
end

function DragonSkillList_New_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonSkillList_New_ui

