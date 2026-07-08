----------------------------
-- Author: Elex
-- Date: 2021-06-16 Wednesday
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
local HeroRecruitView_ui = class("HeroRecruitView_ui")

--#ui propertys


--#function
function HeroRecruitView_ui:create(owner, viewType, paramTable)
	local ret = HeroRecruitView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("HeroRecruitView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function HeroRecruitView_ui:initLang()
	LabelSmoker:setText(self.m_labelHeroList, "169601")
	LabelSmoker:setText(self.m_labelHeroPointsRank, "660001")
end

function HeroRecruitView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroRecruitView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroRecruitView_ui:onClickHeroList(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHeroList", pSender, event)
end

function HeroRecruitView_ui:onClickHeroPointsRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHeroPointsRank", pSender, event)
end

function HeroRecruitView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.hero.recruit.HeroRecruitCell", 1, 2, "HeroRecruitCell")
end

function HeroRecruitView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return HeroRecruitView_ui

