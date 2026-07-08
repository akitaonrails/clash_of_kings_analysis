----------------------------
-- Author: Elex
-- Date: 2022-02-17 Thursday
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
local NewCivilizationView_ui = class("NewCivilizationView_ui")

--#ui propertys


--#function
function NewCivilizationView_ui:create(owner, viewType, paramTable)
	local ret = NewCivilizationView_ui.new()
	CustomUtility:DoRes(518, true)
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("NewCivilizationView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function NewCivilizationView_ui:initLang()
end

function NewCivilizationView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewCivilizationView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewCivilizationView_ui:onHelpButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpButtonClick", pSender, event)
end

function NewCivilizationView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.civilization.prestige.NewCivilizationCell", 1, 4, "NewCivilizationCell")
end

function NewCivilizationView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NewCivilizationView_ui

