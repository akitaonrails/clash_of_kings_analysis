----------------------------
-- Author: Elex
-- Date: 2024-11-22 Friday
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
local DragonBattleS8ChampionRecordView_ui = class("DragonBattleS8ChampionRecordView_ui")

--#ui propertys


--#function
function DragonBattleS8ChampionRecordView_ui:create(owner, viewType, paramTable)
	local ret = DragonBattleS8ChampionRecordView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonBattleS8ChampionRecordView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonBattleS8ChampionRecordView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "52525567")
	LabelSmoker:setText(self.m_lblTitle1, "10200464")
	LabelSmoker:setText(self.m_lblTitle2, "9201335")
	ButtonSmoker:setText(self.m_btnLeft, "52525518")
	ButtonSmoker:setText(self.m_btnRight, "52525519")
	ButtonSmoker:setText(self.m_btnDetail, "10200423")
	ButtonSmoker:setText(self.m_btnSearch, "10200424")
end

function DragonBattleS8ChampionRecordView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonBattleS8ChampionRecordView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonBattleS8ChampionRecordView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function DragonBattleS8ChampionRecordView_ui:onBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnInfo", pSender, event)
end

function DragonBattleS8ChampionRecordView_ui:onBtnLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnLeft", pSender, event)
end

function DragonBattleS8ChampionRecordView_ui:onBtnRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRight", pSender, event)
end

function DragonBattleS8ChampionRecordView_ui:onBtnSub(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSub", pSender, event)
end

function DragonBattleS8ChampionRecordView_ui:onBtnSub(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSub", pSender, event)
end

function DragonBattleS8ChampionRecordView_ui:onBtnSub(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSub", pSender, event)
end

function DragonBattleS8ChampionRecordView_ui:onBtnSub(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSub", pSender, event)
end

function DragonBattleS8ChampionRecordView_ui:onBtnSub(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSub", pSender, event)
end

function DragonBattleS8ChampionRecordView_ui:onBtnSub(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSub", pSender, event)
end

function DragonBattleS8ChampionRecordView_ui:onBtnSub(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSub", pSender, event)
end

function DragonBattleS8ChampionRecordView_ui:onBtnSub(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSub", pSender, event)
end

function DragonBattleS8ChampionRecordView_ui:bottomBlockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "bottomBlockClick", pSender, event)
end

function DragonBattleS8ChampionRecordView_ui:onClickDetail(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetail", pSender, event)
end

function DragonBattleS8ChampionRecordView_ui:onClickSearch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSearch", pSender, event)
end

function DragonBattleS8ChampionRecordView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView1", "game.dragonBattle.S8.DragonBattleS8ChampionRecordPVPCell", 1, 5, "DragonBattleS8ChampionRecordPVPCell")
	TableViewSmoker:createView(self, "m_listTableView2", "game.dragonBattle.S8.DragonBattleS8ChampionRecordPVPCell", 1, 5, "DragonBattleS8ChampionRecordPVPCell")
end

function DragonBattleS8ChampionRecordView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonBattleS8ChampionRecordView_ui

