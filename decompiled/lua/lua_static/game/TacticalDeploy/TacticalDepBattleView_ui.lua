----------------------------
-- Author: Elex
-- Date: 2019-02-19 Tuesday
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
local TacticalDepBattleView_ui = class("TacticalDepBattleView_ui")

--#ui propertys


--#function
function TacticalDepBattleView_ui:create(owner, viewType, paramTable)
	local ret = TacticalDepBattleView_ui.new()
	CustomUtility:LoadUi("TacticalDepBattleView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TacticalDepBattleView_ui:initLang()
	LabelSmoker:setText(self.m_propName, "9700204")
	LabelSmoker:setText(self.m_propValue, "119056")
end

function TacticalDepBattleView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TacticalDepBattleView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TacticalDepBattleView_ui:onClickConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfirm", pSender, event)
end

function TacticalDepBattleView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

function TacticalDepBattleView_ui:initTableView()
	TableViewSmoker:createView(self, "m_propTbl", "game.TacticalDeploy.TacticalDepBattlePropCell", 1, 9, "TacticalDepBattlePropCell")
	TableViewSmoker:createView(self, "m_selectTbl", "game.TacticalDeploy.TacticalDepBattleSelectCell", 1, 3, "TacticalDepBattleSelectCell")
end

function TacticalDepBattleView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TacticalDepBattleView_ui

