----------------------------
-- Author: Elex
-- Date: 2019-07-25 Thursday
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
local ActivityNeutralKingdomView_ui = class("ActivityNeutralKingdomView_ui")

--#ui propertys


--#function
function ActivityNeutralKingdomView_ui:create(owner, viewType, paramTable)
	local ret = ActivityNeutralKingdomView_ui.new()
	CustomUtility:LoadUi("ActivityNeutralKingdomView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ActivityNeutralKingdomView_ui:initLang()
end

function ActivityNeutralKingdomView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ActivityNeutralKingdomView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ActivityNeutralKingdomView_ui:initTableView()
	TableViewSmoker:createView(self, "m_stepList", "game.NeutralLand.ActivityNeutralKingdomCell", 1, 10, "ActivityNeutralKingdomCell")
end

function ActivityNeutralKingdomView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ActivityNeutralKingdomView_ui

