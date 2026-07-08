----------------------------
-- Author: Elex
-- Date: 2025-10-30 Thursday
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
local DragonCave_New_V2_ui = class("DragonCave_New_V2_ui")

--#ui propertys


--#function
function DragonCave_New_V2_ui:create(owner, viewType, paramTable)
	local ret = DragonCave_New_V2_ui.new()
	CustomUtility:DoRes(502, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("DragonCave_New_V2.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonCave_New_V2_ui:initLang()
	LabelSmoker:setText(self.m_informationTxt, "102104")
	LabelSmoker:setText(self.m_skillTxt, "164820")
	LabelSmoker:setText(self.m_changeTxt, "52034834")
	LabelSmoker:setText(self.m_intimacyTxt, "164325")
	LabelSmoker:setText(self.m_pLabelTTF68, "52051965")
	LabelSmoker:setText(self.m_labelFeatureArmy, "52051966")
	ButtonSmoker:setText(self.m_getMthodBtn, "164950")
end

function DragonCave_New_V2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonCave_New_V2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonCave_New_V2_ui:onClickDetail(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetail", pSender, event)
end

function DragonCave_New_V2_ui:onClickInformation(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickInformation", pSender, event)
end

function DragonCave_New_V2_ui:onClickDetail(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetail", pSender, event)
end

function DragonCave_New_V2_ui:OnClickSkill(pSender, event)
	ButtonSmoker:forwardFunction(self, "OnClickSkill", pSender, event)
end

function DragonCave_New_V2_ui:OnClickChange(pSender, event)
	ButtonSmoker:forwardFunction(self, "OnClickChange", pSender, event)
end

function DragonCave_New_V2_ui:onClickIntimacy(pSender, event)
	ButtonSmoker:openUiInScreen(self, "", pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickIntimacy", pSender, event)
end

function DragonCave_New_V2_ui:OnClicktalent(pSender, event)
	ButtonSmoker:forwardFunction(self, "OnClicktalent", pSender, event)
end

function DragonCave_New_V2_ui:onListShare(pSender, event)
	ButtonSmoker:forwardFunction(self, "onListShare", pSender, event)
end

function DragonCave_New_V2_ui:OnClickSpeed(pSender, event)
	ButtonSmoker:forwardFunction(self, "OnClickSpeed", pSender, event)
end

function DragonCave_New_V2_ui:onUpLevelButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onUpLevelButtonClick", pSender, event)
end

function DragonCave_New_V2_ui:onLeftClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeftClick", pSender, event)
end

function DragonCave_New_V2_ui:onRightClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRightClick", pSender, event)
end

function DragonCave_New_V2_ui:onClickChangeTag(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickChangeTag", pSender, event)
end

function DragonCave_New_V2_ui:onChooseCodeClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onChooseCodeClick", pSender, event)
end

function DragonCave_New_V2_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function DragonCave_New_V2_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

function DragonCave_New_V2_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView36", "game.NewDragon.DragonPreviewCell_New", 0, 6, "DragonPreviewCell_New")
end

function DragonCave_New_V2_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonCave_New_V2_ui

