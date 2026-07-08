----------------------------
-- Author: Elex
-- Date: 2019-08-01 Thursday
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
local DragonWarmUpTimeView_ui = class("DragonWarmUpTimeView_ui")

--#ui propertys


--#function
function DragonWarmUpTimeView_ui:create(owner, viewType, paramTable)
	local ret = DragonWarmUpTimeView_ui.new()
	CustomUtility:DoRes(506, true)
	CustomUtility:LoadUi("DragonWarmUpTimeView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonWarmUpTimeView_ui:initLang()
	LabelSmoker:setText(self.m_tipTxt, "140015")
	LabelSmoker:setText(self.m_timeTip, "9711105")
end

function DragonWarmUpTimeView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonWarmUpTimeView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonWarmUpTimeView_ui:onSureClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSureClick", pSender, event)
end

function DragonWarmUpTimeView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.dragonWarmUpBattle.DragonWarmUpTimeCell", 1, 10, "DragonWarmUpTimeCell")
end

function DragonWarmUpTimeView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonWarmUpTimeView_ui

