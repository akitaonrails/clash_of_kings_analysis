----------------------------
-- Author: Elex
-- Date: 2025-09-16 Tuesday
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
local BattleBookSelectView_ui = class("BattleBookSelectView_ui")

--#ui propertys


--#function
function BattleBookSelectView_ui:create(owner, viewType, paramTable)
	local ret = BattleBookSelectView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("BattleBookSelectView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function BattleBookSelectView_ui:initLang()
	LabelSmoker:setText(self.m_propName, "9700204")
	LabelSmoker:setText(self.m_propValue, "119056")
	LabelSmoker:setText(self.m_titleLabel, "52145711")
	ButtonSmoker:setText(self.m_pageBtn1, "361018")
	ButtonSmoker:setText(self.m_pageBtn2, "361019")
	ButtonSmoker:setText(self.m_confirmBtn, "9461731")
end

function BattleBookSelectView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BattleBookSelectView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BattleBookSelectView_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

function BattleBookSelectView_ui:onClickPage(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage", pSender, event)
end

function BattleBookSelectView_ui:onClickPage(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage", pSender, event)
end

function BattleBookSelectView_ui:onClickConfirm(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickConfirm", pSender, event)
end

function BattleBookSelectView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tbAttr", "game.BattleBook.BattleBookAttrNewCell", 1, 6, "BattleBookAttrNewCell")
	TableViewSmoker:createView(self, "m_tbBook", "game.BattleBook.BattleBookSelectNewCell", 1, 5, "BattleBookSelectNewCell")
	TableViewSmoker:createView(self, "m_selectTbl", "game.formationTrain.common.FTBattleSelectCell", 1, 3, "FTBattleSelectCell")
end

function BattleBookSelectView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return BattleBookSelectView_ui

