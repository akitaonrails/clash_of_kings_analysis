----------------------------
-- Author: Elex
-- Date: 2018-03-29 Thursday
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
local CivilizationDonateView_ui = class("CivilizationDonateView_ui")

--#ui propertys


--#function
function CivilizationDonateView_ui:create(owner, viewType)
	local ret = CivilizationDonateView_ui.new()
	CustomUtility:LoadUi("CivilizationDonateView.ccbi", ret, owner, true, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function CivilizationDonateView_ui:initLang()
end

function CivilizationDonateView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationDonateView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivilizationDonateView_ui:onHelpButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpButtonClick", pSender, event)
end

function CivilizationDonateView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.civilization.prestige.CivilizationDonateCell", 1, 10, "CivilizationDonateCell")
end

function CivilizationDonateView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CivilizationDonateView_ui

