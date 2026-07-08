----------------------------
-- Author: Elex
-- Date: 2019-07-02 Tuesday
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
local FavorabilityMainView_ui = class("FavorabilityMainView_ui")

--#ui propertys


--#function
function FavorabilityMainView_ui:create(owner, viewType, paramTable)
	local ret = FavorabilityMainView_ui.new()
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("FavorabilityMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FavorabilityMainView_ui:initLang()
end

function FavorabilityMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FavorabilityMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FavorabilityMainView_ui:onHelpButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpButtonClick", pSender, event)
end

function FavorabilityMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.Favorability.FavorabilityEffectCell", 1, 4, "FavorabilityEffectCell")
end

function FavorabilityMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FavorabilityMainView_ui

