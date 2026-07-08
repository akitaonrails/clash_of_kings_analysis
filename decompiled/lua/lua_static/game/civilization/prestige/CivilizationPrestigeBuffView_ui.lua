----------------------------
-- Author: Elex
-- Date: 2020-04-02 Thursday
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
local CivilizationPrestigeBuffView_ui = class("CivilizationPrestigeBuffView_ui")

--#ui propertys


--#function
function CivilizationPrestigeBuffView_ui:create(owner, viewType, paramTable)
	local ret = CivilizationPrestigeBuffView_ui.new()
	CustomUtility:LoadUi("CivilizationPrestigeBuffView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function CivilizationPrestigeBuffView_ui:initLang()
end

function CivilizationPrestigeBuffView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationPrestigeBuffView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivilizationPrestigeBuffView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function CivilizationPrestigeBuffView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.civilization.prestige.CivilizationPrestigeBuffCell", 1, 10, "CivilizationPrestigeBuffCell")
end

function CivilizationPrestigeBuffView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CivilizationPrestigeBuffView_ui

