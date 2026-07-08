----------------------------
-- Author: Elex
-- Date: 2020-03-05 Thursday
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
local FestivalActVisiteSiteRankView_ui = class("FestivalActVisiteSiteRankView_ui")

--#ui propertys


--#function
function FestivalActVisiteSiteRankView_ui:create(owner, viewType, paramTable)
	local ret = FestivalActVisiteSiteRankView_ui.new()
	CustomUtility:LoadUi("FestivalActVisiteSiteRankView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActVisiteSiteRankView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "681682")
	LabelSmoker:setText(self.m_descLabel, "681683")
end

function FestivalActVisiteSiteRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActVisiteSiteRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActVisiteSiteRankView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function FestivalActVisiteSiteRankView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableview", "game.FestivalActivities.FestivalActVisiteSiteRankCell", 1, 6, "FestivalActVisiteSiteRankCell")
end

function FestivalActVisiteSiteRankView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActVisiteSiteRankView_ui

