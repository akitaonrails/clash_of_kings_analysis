----------------------------
-- Author: Elex
-- Date: 2020-07-07 Tuesday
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
local FestivalActFireworkRankView_ui = class("FestivalActFireworkRankView_ui")

--#ui propertys


--#function
function FestivalActFireworkRankView_ui:create(owner, viewType, paramTable)
	local ret = FestivalActFireworkRankView_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("FestivalActFireworkRankView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActFireworkRankView_ui:initLang()
	LabelSmoker:setText(self.m_lb5, "113862")
	LabelSmoker:setText(self.m_lb1, "170008")
	LabelSmoker:setText(self.m_lb2, "42600021")
	LabelSmoker:setText(self.m_lb3, "671004")
	LabelSmoker:setText(self.m_lb4, "102139")
	LabelSmoker:setText(self.m_lbRank, "105347")
end

function FestivalActFireworkRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActFireworkRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActFireworkRankView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function FestivalActFireworkRankView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.SixAnniversary.FestivalActFireworkRankCell", 1, 3, "FestivalActFireworkRankCell")
end

function FestivalActFireworkRankView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActFireworkRankView_ui

