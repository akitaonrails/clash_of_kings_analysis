----------------------------
-- Author: Elex
-- Date: 2019-06-04 Tuesday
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
local FavorabilityDonateView_ui = class("FavorabilityDonateView_ui")

--#ui propertys


--#function
function FavorabilityDonateView_ui:create(owner, viewType, paramTable)
	local ret = FavorabilityDonateView_ui.new()
	CustomUtility:LoadUi("FavorabilityDonateView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FavorabilityDonateView_ui:initLang()
end

function FavorabilityDonateView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FavorabilityDonateView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FavorabilityDonateView_ui:onHelpButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpButtonClick", pSender, event)
end

function FavorabilityDonateView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.Favorability.FavorabilityDonateCell", 1, 5, "FavorabilityDonateCell")
end

function FavorabilityDonateView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FavorabilityDonateView_ui

