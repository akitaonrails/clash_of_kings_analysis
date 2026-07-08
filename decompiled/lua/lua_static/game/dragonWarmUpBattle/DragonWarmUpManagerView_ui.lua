----------------------------
-- Author: Elex
-- Date: 2019-05-31 Friday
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
local DragonWarmUpManagerView_ui = class("DragonWarmUpManagerView_ui")

--#ui propertys


--#function
function DragonWarmUpManagerView_ui:create(owner, viewType, paramTable)
	local ret = DragonWarmUpManagerView_ui.new()
	CustomUtility:DoRes(506, true)
	CustomUtility:LoadUi("DragonWarmUpManagerView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonWarmUpManagerView_ui:initLang()
	LabelSmoker:setText(self.m_txt1, "5200023")
	LabelSmoker:setText(self.m_txt2, "9711046")
	LabelSmoker:setText(self.m_nameLabel, "140047")
	LabelSmoker:setText(self.m_powerLabel, "140038")
	LabelSmoker:setText(self.m_stateLabel, "140048")
end

function DragonWarmUpManagerView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonWarmUpManagerView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonWarmUpManagerView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.dragonWarmUpBattle.DragonWarmUpManagerCell", 1, 7, "DragonWarmUpManagerCell")
end

function DragonWarmUpManagerView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonWarmUpManagerView_ui

