----------------------------
-- Author: Elex
-- Date: 2017-07-17 17:48:31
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
local CivilizationView_ui = class("CivilizationView_ui")

--#ui propertys


--#function
function CivilizationView_ui:create(owner, viewType)
	local ret = CivilizationView_ui.new()
	CustomUtility:LoadUi("CivilizationView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	ret:initTableView()
	return ret
end

function CivilizationView_ui:initLang()
end

function CivilizationView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivilizationView_ui:onDonateButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDonateButtonClick", pSender, event)
end

function CivilizationView_ui:onShopButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onShopButtonClick", pSender, event)
end

function CivilizationView_ui:onDetailButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onDetailButtonClick", pSender, event)
end

function CivilizationView_ui:onHelpButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpButtonClick", pSender, event)
end

function CivilizationView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.civilization.prestige.CivilizationCell", 1, 9, "CivilizationCell")
end

function CivilizationView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CivilizationView_ui

