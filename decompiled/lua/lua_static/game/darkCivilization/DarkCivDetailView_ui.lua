----------------------------
-- Author: Elex
-- Date: 2019-12-27 Friday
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
local DarkCivDetailView_ui = class("DarkCivDetailView_ui")

--#ui propertys


--#function
function DarkCivDetailView_ui:create(owner, viewType, paramTable)
	local ret = DarkCivDetailView_ui.new()
	CustomUtility:LoadUi("DarkCivDetailView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DarkCivDetailView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "101528")
	LabelSmoker:setText(self.m_tagLabel, "9711733")
	LabelSmoker:setText(self.m_allLabel, "9711734")
	ButtonSmoker:setText(self.m_btnTroop, "9711731")
	ButtonSmoker:setText(self.m_btnExpla, "108730")
end

function DarkCivDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DarkCivDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DarkCivDetailView_ui:onClickTroop(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTroop", pSender, event)
end

function DarkCivDetailView_ui:onClickExpla(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickExpla", pSender, event)
end

function DarkCivDetailView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableReward", "game.darkCivilization.DarkCivGainCell", 1, 4, "DarkCivGainCell")
end

function DarkCivDetailView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DarkCivDetailView_ui

