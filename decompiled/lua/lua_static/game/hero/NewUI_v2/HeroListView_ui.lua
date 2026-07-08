----------------------------
-- Author: Elex
-- Date: 2025-10-24 Friday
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
local HeroListView_ui = class("HeroListView_ui")

--#ui propertys


--#function
function HeroListView_ui:create(owner, viewType, paramTable)
	local ret = HeroListView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("HeroListView_v2.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function HeroListView_ui:initLang()
	LabelSmoker:setText(self.m_skillTypeLab_1, "360158")
	LabelSmoker:setText(self.m_skillTypeLab_2, "360159")
	LabelSmoker:setText(self.m_skillTypeLab_3, "360160")
	LabelSmoker:setText(self.m_skillTypeLab_4, "360161")
	LabelSmoker:setText(self.m_skillTypeLab_5, "360162")
	LabelSmoker:setText(self.m_skillTypeLab_6, "360163")
end

function HeroListView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroListView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroListView_ui:onClickBtnTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTab", pSender, event)
end

function HeroListView_ui:onClickBtnTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTab", pSender, event)
end

function HeroListView_ui:onClickBtnTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTab", pSender, event)
end

function HeroListView_ui:onClickBtnTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTab", pSender, event)
end

function HeroListView_ui:onClickBtnSlot(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnSlot", pSender, event)
end

function HeroListView_ui:onReleaseAll(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReleaseAll", pSender, event)
end

function HeroListView_ui:onEmpty(pSender, event)
	ButtonSmoker:forwardFunction(self, "onEmpty", pSender, event)
end

function HeroListView_ui:onTipsInfoButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipsInfoButtonClick", pSender, event)
end

function HeroListView_ui:onClickSOK(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSOK", pSender, event)
end

function HeroListView_ui:onClickBtnCheck(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnCheck", pSender, event)
end

function HeroListView_ui:onControlButton35(pSender, event)
	ButtonSmoker:forwardFunction(self, "onControlButton35", pSender, event)
end

function HeroListView_ui:onClickBtnTag(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTag", pSender, event)
end

function HeroListView_ui:onClickBtnTag(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTag", pSender, event)
end

function HeroListView_ui:onClickBtnTag(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTag", pSender, event)
end

function HeroListView_ui:onClickBtnTag(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTag", pSender, event)
end

function HeroListView_ui:onClickBtnTag(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTag", pSender, event)
end

function HeroListView_ui:onClickBtnTag(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTag", pSender, event)
end

function HeroListView_ui:onClickBtnTabNew(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTabNew", pSender, event)
end

function HeroListView_ui:onClickBtnTabNew(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTabNew", pSender, event)
end

function HeroListView_ui:onClickBtnTabNew(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTabNew", pSender, event)
end

function HeroListView_ui:onClickBtnTabNew(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTabNew", pSender, event)
end

function HeroListView_ui:onSortClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSortClickBtn", pSender, event)
end

function HeroListView_ui:onSortTypeClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSortTypeClickBtn", pSender, event)
end

function HeroListView_ui:onSortTypeClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSortTypeClickBtn", pSender, event)
end

function HeroListView_ui:onSortTypeClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSortTypeClickBtn", pSender, event)
end

function HeroListView_ui:onSortTypeClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSortTypeClickBtn", pSender, event)
end

function HeroListView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.hero.NewUI_v2.HeroListCell", 1, 4, "HeroListCell_v2")
	TableViewSmoker:createView(self, "m_tableViewBuff", "game.hero.NewUI_v2.HeroListCell", 1, 4, "HeroListCell_v2")
end

function HeroListView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return HeroListView_ui

