----------------------------
-- Author: Elex
-- Date: 2018-08-29 Wednesday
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
local DragonInfoView_ui = class("DragonInfoView_ui")

--#ui propertys


--#function
function DragonInfoView_ui:create(owner, viewType, paramTable)
	local ret = DragonInfoView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonInfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonInfoView_ui:initLang()
	LabelSmoker:setText(self.m_levelUpInfo, "139099")
	LabelSmoker:setText(self.m_powerText, "169629")
	LabelSmoker:setText(self.m_skillAllTIps, "164604")
	LabelSmoker:setText(self.m_nextSkillInfo, "164820")
	LabelSmoker:setText(self.m_nextLevelInfo, "139100")
	ButtonSmoker:setText(self.m_upgradeBtn, "164431")
end

function DragonInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonInfoView_ui:onClickGold(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGold", pSender, event)
end

function DragonInfoView_ui:onClickResource(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickResource", pSender, event)
end

function DragonInfoView_ui:onClickUpgrade(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUpgrade", pSender, event)
end

function DragonInfoView_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView21", "game.NewDragon.DragonInfoCell_New", 1, 12, "DragonInfoCell_New")
	TableViewSmoker:createView(self, "m_detailTableView", "game.NewDragon.DragonInfoNewCell", 1, 7, "DragonInfoNewCell")
end

function DragonInfoView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonInfoView_ui

