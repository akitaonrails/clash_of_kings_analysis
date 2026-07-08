----------------------------
-- Author: Elex
-- Date: 2017-10-25 Wednesday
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
local DragonInfo_New_ui = class("DragonInfo_New_ui")

--#ui propertys


--#function
function DragonInfo_New_ui:create(owner, viewType)
	local ret = DragonInfo_New_ui.new()
	CustomUtility:DoRes(305, true)
	CustomUtility:DoRes(502, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("DragonInfo_New.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then		owner:initTableViewByOwner()
	else		ret:initTableView()	end	return ret
end

function DragonInfo_New_ui:initLang()
	LabelSmoker:setText(self.m_nextLevelInfo, "139100")
	LabelSmoker:setText(self.m_nextSkillInfo, "164820")
	LabelSmoker:setText(self.m_levelUpInfo, "139099")
	LabelSmoker:setText(self.m_skillAllTIps, "164604")
	LabelSmoker:setText(self.m_luckyDayReduceLbl, "139099")
	ButtonSmoker:setText(self.m_upgradeBtn, "164431")
end

function DragonInfo_New_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonInfo_New_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonInfo_New_ui:onClickResource(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickResource", pSender, event)
end

function DragonInfo_New_ui:onClickGold(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGold", pSender, event)
end

function DragonInfo_New_ui:onClickUpgrade(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickUpgrade", pSender, event)
end

function DragonInfo_New_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView21", "game.NewDragon.DragonInfoCell_New", 1, 12, "DragonInfoCell_New")
end

function DragonInfo_New_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonInfo_New_ui

