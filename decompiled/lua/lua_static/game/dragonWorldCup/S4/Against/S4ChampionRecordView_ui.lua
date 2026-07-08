----------------------------
-- Author: Elex
-- Date: 2021-05-10 Monday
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
local S4ChampionRecordView_ui = class("S4ChampionRecordView_ui")

--#ui propertys


--#function
function S4ChampionRecordView_ui:create(owner, viewType, paramTable)
	local ret = S4ChampionRecordView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonWorldCupS4ChampionRecordView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function S4ChampionRecordView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "52133111")
	LabelSmoker:setText(self.m_lblTitle1, "52133111")
	ButtonSmoker:setText(self.m_btnLeft, "10200422")
	ButtonSmoker:setText(self.m_btnRight, "10200422")
	ButtonSmoker:setText(self.m_btnDetail, "10200423")
	ButtonSmoker:setText(self.m_btnSearch, "10200424")
end

function S4ChampionRecordView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function S4ChampionRecordView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function S4ChampionRecordView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function S4ChampionRecordView_ui:onBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnInfo", pSender, event)
end

function S4ChampionRecordView_ui:onBtnLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnLeft", pSender, event)
end

function S4ChampionRecordView_ui:onBtnRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRight", pSender, event)
end

function S4ChampionRecordView_ui:onBtnSub(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSub", pSender, event)
end

function S4ChampionRecordView_ui:onBtnSub(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSub", pSender, event)
end

function S4ChampionRecordView_ui:onBtnSub(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSub", pSender, event)
end

function S4ChampionRecordView_ui:onBtnSub(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSub", pSender, event)
end

function S4ChampionRecordView_ui:onBtnSub(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSub", pSender, event)
end

function S4ChampionRecordView_ui:onBtnSub(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSub", pSender, event)
end

function S4ChampionRecordView_ui:onBtnSub(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSub", pSender, event)
end

function S4ChampionRecordView_ui:onBtnSub(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSub", pSender, event)
end

function S4ChampionRecordView_ui:bottomBlockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "bottomBlockClick", pSender, event)
end

function S4ChampionRecordView_ui:onClickDetail(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetail", pSender, event)
end

function S4ChampionRecordView_ui:onClickSearch(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSearch", pSender, event)
end

function S4ChampionRecordView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView1", "game.dragonWorldCup.S4.Against.S4ChampionRecordPVPCell", 1, 5, "DragonWorldCupS4ChampionRecordPVPCell")
	TableViewSmoker:createView(self, "m_listTableView2", "game.dragonWorldCup.S4.Against.S4ChampionRecordPVPCell", 1, 5, "DragonWorldCupS4ChampionRecordPVPCell")
end

function S4ChampionRecordView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return S4ChampionRecordView_ui

