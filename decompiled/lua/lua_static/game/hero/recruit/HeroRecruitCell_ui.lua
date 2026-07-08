----------------------------
-- Author: Elex
-- Date: 2022-12-06 Tuesday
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
local HeroRecruitCell_ui = class("HeroRecruitCell_ui")

--#ui propertys


--#function
function HeroRecruitCell_ui:create(owner, viewType, paramTable)
	local ret = HeroRecruitCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("HeroRecruitCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function HeroRecruitCell_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF52, "169934")
	LabelSmoker:setText(self.m_labelFree, "103672")
	LabelSmoker:setText(self.m_pLabelTTF53, "169935")
	LabelSmoker:setText(self.m_pLabelTTF100, "683248")
end

function HeroRecruitCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroRecruitCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroRecruitCell_ui:onClickBtnPreview(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnPreview", pSender, event)
end

function HeroRecruitCell_ui:onClickBtnRate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRate", pSender, event)
end

function HeroRecruitCell_ui:onClickBtnCardPool(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnCardPool", pSender, event)
end

function HeroRecruitCell_ui:onClickBtnPreview(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnPreview", pSender, event)
end

function HeroRecruitCell_ui:onClickBtnRate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRate", pSender, event)
end

function HeroRecruitCell_ui:onClickBtnRecruit1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRecruit1", pSender, event)
end

function HeroRecruitCell_ui:onClickBtnRecruit10(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRecruit10", pSender, event)
end

function HeroRecruitCell_ui:onClickBtnRecruit100(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnRecruit100", pSender, event)
end

function HeroRecruitCell_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.hero.recruit.HeroRecruitItemCell", 0, 5, "HeroRecruitItemCell")
end

function HeroRecruitCell_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return HeroRecruitCell_ui

