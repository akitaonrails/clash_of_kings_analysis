----------------------------
-- Author: Elex
-- Date: 2020-03-30 Monday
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
local CivilizationCelebrationView_ui = class("CivilizationCelebrationView_ui")

--#ui propertys


--#function
function CivilizationCelebrationView_ui:create(owner, viewType, paramTable)
	local ret = CivilizationCelebrationView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("CivilizationCelebrationView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function CivilizationCelebrationView_ui:initLang()
	LabelSmoker:setText(self.m_tipsLabel, "623056")
	LabelSmoker:setText(self.m_lblDes, "149926")
	LabelSmoker:setText(self.m_lblBuffTitle, "623054")
end

function CivilizationCelebrationView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationCelebrationView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivilizationCelebrationView_ui:initTableView()
	TableViewSmoker:createView(self, "m_buffTableView", "game.civilization.Carnival.CivilizationCelebrationBuffDesCell", 1, 20, "CivilizationCelebrationBuffDesCell")
	TableViewSmoker:createView(self, "m_itemTableView", "game.civilization.Carnival.CivilizationCelebrationBuffCell", 1, 20, "CivilizationCelebrationBuffCell")
end

function CivilizationCelebrationView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CivilizationCelebrationView_ui

