----------------------------
-- Author: Elex
-- Date: 2020-12-03 Thursday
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
local DragonSkillSwitchView_ui = class("DragonSkillSwitchView_ui")

--#ui propertys


--#function
function DragonSkillSwitchView_ui:create(owner, viewType, paramTable)
	local ret = DragonSkillSwitchView_ui.new()
	CustomUtility:LoadUi("DragonSkillSwitchView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonSkillSwitchView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF48, "52034835")
	LabelSmoker:setText(self.m_pLabelTTF49, "52034835")
	LabelSmoker:setText(self.m_pLabelTTF50, "52034835")
	LabelSmoker:setText(self.m_pLabelTTF51, "52034835")
	LabelSmoker:setText(self.m_pLabelTTF52, "52034835")
	ButtonSmoker:setText(self.m_activeBtn, "52034834")
end

function DragonSkillSwitchView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonSkillSwitchView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonSkillSwitchView_ui:onClickSkillList(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSkillList", pSender, event)
end

function DragonSkillSwitchView_ui:onClickPage1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage1", pSender, event)
end

function DragonSkillSwitchView_ui:onClickPage2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage2", pSender, event)
end

function DragonSkillSwitchView_ui:onClickPage3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage3", pSender, event)
end

function DragonSkillSwitchView_ui:onClickPage4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage4", pSender, event)
end

function DragonSkillSwitchView_ui:onClickPage5(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage5", pSender, event)
end

function DragonSkillSwitchView_ui:onClickName1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickName1", pSender, event)
end

function DragonSkillSwitchView_ui:onClickName2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickName2", pSender, event)
end

function DragonSkillSwitchView_ui:onClickName3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickName3", pSender, event)
end

function DragonSkillSwitchView_ui:onClickName4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickName4", pSender, event)
end

function DragonSkillSwitchView_ui:onClickName5(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickName5", pSender, event)
end

function DragonSkillSwitchView_ui:onClickActive(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickActive", pSender, event)
end

function DragonSkillSwitchView_ui:onClickDetail(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetail", pSender, event)
end

function DragonSkillSwitchView_ui:initTableView()
	TableViewSmoker:createView(self, "m_skillTable", "game.NewDragon.NewDragon_V2.DragonSkillTblCell", 1, 3, "DragonSkillTblCell")
end

function DragonSkillSwitchView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonSkillSwitchView_ui

