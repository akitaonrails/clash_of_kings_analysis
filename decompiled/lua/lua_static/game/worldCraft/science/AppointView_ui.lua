----------------------------
-- Author: Elex
-- Date: 2020-07-28 Tuesday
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
local AppointView_ui = class("AppointView_ui")

--#ui propertys


--#function
function AppointView_ui:create(owner, viewType, paramTable)
	local ret = AppointView_ui.new()
	CustomUtility:LoadUi("WorldCraftAppointView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AppointView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF38, "45000817")
	LabelSmoker:setText(self.m_pLabelTTF40, "45000819")
	LabelSmoker:setText(self.m_nameText, "45000816")
	ButtonSmoker:setText(self.m_okBtn, "confirm")
	ButtonSmoker:setText(self.m_laterBtn, "45000217")
end

function AppointView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AppointView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AppointView_ui:onClickAppoint(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAppoint", pSender, event)
end

function AppointView_ui:onClickLater(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLater", pSender, event)
end

function AppointView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.worldCraft.duel.SelectCell", 1, 4, "WorldCraftSelectCell")
end

function AppointView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AppointView_ui

