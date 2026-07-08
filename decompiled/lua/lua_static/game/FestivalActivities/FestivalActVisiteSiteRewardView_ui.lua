----------------------------
-- Author: Elex
-- Date: 2020-03-03 Tuesday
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
local FestivalActVisiteSiteRewardView_ui = class("FestivalActVisiteSiteRewardView_ui")

--#ui propertys


--#function
function FestivalActVisiteSiteRewardView_ui:create(owner, viewType, paramTable)
	local ret = FestivalActVisiteSiteRewardView_ui.new()
	CustomUtility:LoadUi("FestivalActVisiteSiteRewardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActVisiteSiteRewardView_ui:initLang()
	LabelSmoker:setText(self.m_lbsubTile, "650032")
	LabelSmoker:setText(self.m_titleLabel, "190371")
	LabelSmoker:setText(self.m_descLabel, "650033")
end

function FestivalActVisiteSiteRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActVisiteSiteRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActVisiteSiteRewardView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function FestivalActVisiteSiteRewardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableview", "game.FestivalActivities.FestivalActVisiteSiteRewardCell", 1, 6, "FestivalActVisiteSiteRewardCell")
end

function FestivalActVisiteSiteRewardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActVisiteSiteRewardView_ui

