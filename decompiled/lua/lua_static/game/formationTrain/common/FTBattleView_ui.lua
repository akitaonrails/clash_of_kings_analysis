----------------------------
-- Author: Elex
-- Date: 2020-02-17 Monday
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
local FTBattleView_ui = class("FTBattleView_ui")

--#ui propertys


--#function
function FTBattleView_ui:create(owner, viewType, paramTable)
	local ret = FTBattleView_ui.new()
	CustomUtility:LoadUi("FTBattleView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FTBattleView_ui:initLang()
	LabelSmoker:setText(self.m_propName, "9700204")
	LabelSmoker:setText(self.m_propValue, "119056")
end

function FTBattleView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FTBattleView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FTBattleView_ui:onClickConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfirm", pSender, event)
end

function FTBattleView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

function FTBattleView_ui:initTableView()
	TableViewSmoker:createView(self, "m_propTbl", "game.formationTrain.common.FTBattlePropCell", 1, 9, "FTBattlePropCell")
	TableViewSmoker:createView(self, "m_selectTbl", "game.formationTrain.common.FTBattleSelectCell", 1, 3, "FTBattleSelectCell")
end

function FTBattleView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FTBattleView_ui

