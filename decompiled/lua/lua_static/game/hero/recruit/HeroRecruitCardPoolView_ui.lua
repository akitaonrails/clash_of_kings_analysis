----------------------------
-- Author: Elex
-- Date: 2024-06-11 Tuesday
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
local HeroRecruitCardPoolView_ui = class("HeroRecruitCardPoolView_ui")

--#ui propertys


--#function
function HeroRecruitCardPoolView_ui:create(owner, viewType, paramTable)
	local ret = HeroRecruitCardPoolView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("HeroRecruitCardPoolView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function HeroRecruitCardPoolView_ui:initLang()
	LabelSmoker:setText(self.m_tip1, "683882")
	LabelSmoker:setText(self.m_tip2, "683883")
	LabelSmoker:setText(self.m_titleLabel, "683880")
	ButtonSmoker:setText(self.m_btnConfirm, "683884")
end

function HeroRecruitCardPoolView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroRecruitCardPoolView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroRecruitCardPoolView_ui:onClickBtnReset(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnReset", pSender, event)
end

function HeroRecruitCardPoolView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function HeroRecruitCardPoolView_ui:onClickBtnConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnConfirm", pSender, event)
end

function HeroRecruitCardPoolView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView2", "game.hero.recruit.HeroRecruitItemCell", 0, 5, "HeroRecruitItemCell")
	TableViewSmoker:createView(self, "m_tableView", "game.hero.recruit.HeroRecruitItemCell", 0, 5, "HeroRecruitItemCell")
end

function HeroRecruitCardPoolView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return HeroRecruitCardPoolView_ui

