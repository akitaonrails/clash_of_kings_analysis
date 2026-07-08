----------------------------
-- Author: Elex
-- Date: 2024-07-22 Monday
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
local DragonSkillUpgradeView_New2_ui = class("DragonSkillUpgradeView_New2_ui")

--#ui propertys


--#function
function DragonSkillUpgradeView_New2_ui:create(owner, viewType, paramTable)
	local ret = DragonSkillUpgradeView_New2_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(6, true)
	CustomUtility:LoadUi("DragonSkillUpgradeView_New2.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonSkillUpgradeView_New2_ui:initLang()
	LabelSmoker:setText(self.m_ListTitle, "164820")
	LabelSmoker:setText(self.m_ResLabel, "139099")
	LabelSmoker:setText(self.m_gemFilterColor, "9711872")
	LabelSmoker:setText(self.m_labelGemColor0, "119048")
	LabelSmoker:setText(self.m_labelGemColor1, "119047")
	LabelSmoker:setText(self.m_labelGemColor2, "119046")
	LabelSmoker:setText(self.m_labelGemColor3, "119045")
	LabelSmoker:setText(self.m_labelGemColor4, "119044")
	LabelSmoker:setText(self.m_labelGemColor5, "119043")
	LabelSmoker:setText(self.m_gemFilterType, "670071")
	LabelSmoker:setText(self.m_labelSelectType1, "128000")
	LabelSmoker:setText(self.m_labelSelectType2, "128001")
	LabelSmoker:setText(self.m_labelSelectType3, "128002")
	LabelSmoker:setText(self.m_gemFilterType, "105411")
	LabelSmoker:setText(self.m_labelSelectClass1, "52512321")
	LabelSmoker:setText(self.m_labelSelectClass2, "52512322")
	LabelSmoker:setText(self.m_labelSelectClass3, "52512662")
	LabelSmoker:setText(self.m_labelSelectClass4, "52512876")
	LabelSmoker:setText(self.m_labelGemAll, "139290")
	LabelSmoker:setText(self.m_gemFilterType, "670071")
	LabelSmoker:setText(self.m_labelSkillType1, "128000")
	LabelSmoker:setText(self.m_labelSkillType2, "128001")
	LabelSmoker:setText(self.m_labelSkillType3, "128002")
	LabelSmoker:setText(self.m_labelSkillType4, "128002")
	LabelSmoker:setText(self.m_labelSkillType5, "128002")
	LabelSmoker:setText(self.m_labelSkillType6, "128002")
	ButtonSmoker:setText(self.n_quickBtn, "105149")
	ButtonSmoker:setText(self.m_searchBtn, "106227")
	ButtonSmoker:setText(self.m_getMoreBtn2, "164950")
	ButtonSmoker:setText(self.m_btnGemOk, "confirm")
end

function DragonSkillUpgradeView_New2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonSkillUpgradeView_New2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonSkillUpgradeView_New2_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

function DragonSkillUpgradeView_New2_ui:onClickUpgrade(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUpgrade", pSender, event)
end

function DragonSkillUpgradeView_New2_ui:onClickQuickLv(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickQuickLv", pSender, event)
end

function DragonSkillUpgradeView_New2_ui:onAddClick1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick1", pSender, event)
end

function DragonSkillUpgradeView_New2_ui:onAddClick2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAddClick2", pSender, event)
end

function DragonSkillUpgradeView_New2_ui:onClickSearch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSearch", pSender, event)
end

function DragonSkillUpgradeView_New2_ui:onClickGetBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetBtn", pSender, event)
end

function DragonSkillUpgradeView_New2_ui:onClickBtnColor6(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnColor6", pSender, event)
end

function DragonSkillUpgradeView_New2_ui:onClickBtnColor5(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnColor5", pSender, event)
end

function DragonSkillUpgradeView_New2_ui:onClickBtnColor4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnColor4", pSender, event)
end

function DragonSkillUpgradeView_New2_ui:onClickBtnColor3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnColor3", pSender, event)
end

function DragonSkillUpgradeView_New2_ui:onClickBtnColor2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnColor2", pSender, event)
end

function DragonSkillUpgradeView_New2_ui:onClickBtnColor1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnColor1", pSender, event)
end

function DragonSkillUpgradeView_New2_ui:onClickBtnSelectType1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSelectType1", pSender, event)
end

function DragonSkillUpgradeView_New2_ui:onClickBtnSelectType2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSelectType2", pSender, event)
end

function DragonSkillUpgradeView_New2_ui:onClickBtnSelectType3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSelectType3", pSender, event)
end

function DragonSkillUpgradeView_New2_ui:onClickBtnSelectClass1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSelectClass1", pSender, event)
end

function DragonSkillUpgradeView_New2_ui:onClickBtnSelectClass2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSelectClass2", pSender, event)
end

function DragonSkillUpgradeView_New2_ui:onClickBtnSelectClass3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSelectClass3", pSender, event)
end

function DragonSkillUpgradeView_New2_ui:onClickBtnSelectClass4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSelectClass4", pSender, event)
end

function DragonSkillUpgradeView_New2_ui:onClickBtnAll(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnAll", pSender, event)
end

function DragonSkillUpgradeView_New2_ui:onClickBtnOk(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnOk", pSender, event)
end

function DragonSkillUpgradeView_New2_ui:onClickBtnSkillType(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSkillType", pSender, event)
end

function DragonSkillUpgradeView_New2_ui:onClickBtnSkillType(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSkillType", pSender, event)
end

function DragonSkillUpgradeView_New2_ui:onClickBtnSkillType(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSkillType", pSender, event)
end

function DragonSkillUpgradeView_New2_ui:onClickBtnSkillType(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSkillType", pSender, event)
end

function DragonSkillUpgradeView_New2_ui:onClickBtnSkillType(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSkillType", pSender, event)
end

function DragonSkillUpgradeView_New2_ui:onClickBtnSkillType(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSkillType", pSender, event)
end

function DragonSkillUpgradeView_New2_ui:onSelectBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSelectBtnClick", pSender, event)
end

function DragonSkillUpgradeView_New2_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableChange", "game.NewDragon.NewDragonSkillChangeCell_New", 1, 6, "NewDragonSkillChangeCell_New")
	TableViewSmoker:createView(self, "m_tableUpgrade", "game.NewDragon.NewDragon_V2.DragonSkillUpgradeCell_New", 1, 5, "DragonSkillUpgradeCell_New")
end

function DragonSkillUpgradeView_New2_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonSkillUpgradeView_New2_ui

