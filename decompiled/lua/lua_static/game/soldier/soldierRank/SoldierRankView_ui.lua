----------------------------
-- Author: Elex
-- Date: 2020-09-30 Wednesday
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
local SoldierRankView_ui = class("SoldierRankView_ui")

--#ui propertys


--#function
function SoldierRankView_ui:create(owner, viewType, paramTable)
	local ret = SoldierRankView_ui.new()
	CustomUtility:LoadUi("SoldierRankView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function SoldierRankView_ui:initLang()
	LabelSmoker:setText(self.m_myHeroTitle, "9711497")
	LabelSmoker:setText(self.m_globalRankTitle, "195003")
	LabelSmoker:setText(self.m_localRankTitle, "195004")
	LabelSmoker:setText(self.m_rankGlobal, "182079")
	LabelSmoker:setText(self.m_labelPower, "182081")
	LabelSmoker:setText(self.m_totalHeroRecruitPoints, "9711498")
end

function SoldierRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SoldierRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SoldierRankView_ui:onClickMyCityBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMyCityBtn", pSender, event)
end

function SoldierRankView_ui:onClickGlobalRankBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGlobalRankBtn", pSender, event)
end

function SoldierRankView_ui:onClickLocalRankBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLocalRankBtn", pSender, event)
end

function SoldierRankView_ui:initTableView()
	TableViewSmoker:createView(self, "m_scoreTbl", "game.soldier.soldierRank.SoldierRankCell", 1, 5, "SoldierRankCell")
end

function SoldierRankView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SoldierRankView_ui

