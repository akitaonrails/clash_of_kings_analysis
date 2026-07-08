----------------------------
-- Author: Elex
-- Date: 2020-05-06 Wednesday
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
local DarkCivRewardView_ui = class("DarkCivRewardView_ui")

--#ui propertys


--#function
function DarkCivRewardView_ui:create(owner, viewType, paramTable)
	local ret = DarkCivRewardView_ui.new()
	CustomUtility:LoadUi("DarkCivRewardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DarkCivRewardView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "114109")
	LabelSmoker:setText(self.m_lblPlayerNameDes, "9900219")
	LabelSmoker:setText(self.m_lblKillDes, "9711986")
	LabelSmoker:setText(self.m_lblRankRewardDes, "140041")
	ButtonSmoker:setText(self.m_btnLeft, "3200031")
	ButtonSmoker:setText(self.m_btnRight, "9711985")
end

function DarkCivRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DarkCivRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DarkCivRewardView_ui:onBtnLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnLeft", pSender, event)
end

function DarkCivRewardView_ui:onBtnRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRight", pSender, event)
end

function DarkCivRewardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_rewardsTableView", "game.darkCivilization.DarkCivRewardCell", 1, 5, "DarkCivRewardCell")
	TableViewSmoker:createView(self, "m_rankTableView", "game.darkCivilization.DarkCivKillRankCell", 1, 5, "DarkCivKillRankCell")
	TableViewSmoker:createView(self, "m_rewardsTableViewNew", "game.darkCivilization.DarkCivRewardCell", 1, 5, "DarkCivRewardCell")
end

function DarkCivRewardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DarkCivRewardView_ui

