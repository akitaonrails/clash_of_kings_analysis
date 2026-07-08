----------------------------
-- Author: Elex
-- Date: 2021-06-02 Wednesday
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
local S4ChampionNextMatchView_ui = class("S4ChampionNextMatchView_ui")

--#ui propertys


--#function
function S4ChampionNextMatchView_ui:create(owner, viewType, paramTable)
	local ret = S4ChampionNextMatchView_ui.new()
	CustomUtility:DoRes(513, true)
	CustomUtility:DoRes(516, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonWorldCupS4ChampionNextMatchView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function S4ChampionNextMatchView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "52133113")
	LabelSmoker:setText(self.m_lblFinalTitle, "10200459")
	LabelSmoker:setText(self.m_lblTitle3, "149254")
	ButtonSmoker:setText(self.m_btnLeft, "10200402")
	ButtonSmoker:setText(self.m_btnRight, "10200403")
	ButtonSmoker:setText(self.m_btnManager, "140043")
	ButtonSmoker:setText(self.m_btnJoin, "4514015")
	ButtonSmoker:setText(self.m_btnSelectTime, "140274")
	ButtonSmoker:setText(self.m_btnRecord, "9711008")
end

function S4ChampionNextMatchView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function S4ChampionNextMatchView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function S4ChampionNextMatchView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function S4ChampionNextMatchView_ui:onBtnReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnReward", pSender, event)
end

function S4ChampionNextMatchView_ui:onBtnLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnLeft", pSender, event)
end

function S4ChampionNextMatchView_ui:onBtnRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRight", pSender, event)
end

function S4ChampionNextMatchView_ui:onLiveClickBlue(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLiveClickBlue", pSender, event)
end

function S4ChampionNextMatchView_ui:onLiveClickRed(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLiveClickRed", pSender, event)
end

function S4ChampionNextMatchView_ui:onClickManagerBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickManagerBtn", pSender, event)
end

function S4ChampionNextMatchView_ui:onClickJoinBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickJoinBtn", pSender, event)
end

function S4ChampionNextMatchView_ui:onClickSelectTimeBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelectTimeBtn", pSender, event)
end

function S4ChampionNextMatchView_ui:onClickRecordBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRecordBtn", pSender, event)
end

function S4ChampionNextMatchView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView1", "game.dragonWorldCup.S4.Against.S4ChampionNextMatchCell", 1, 5, "DragonWorldCupS4ChampionNextMatchCell")
	TableViewSmoker:createView(self, "m_listTableView2", "game.dragonWorldCup.S4.Against.S4ChampionNextMatchCell", 1, 5, "DragonWorldCupS4ChampionNextMatchCell")
end

function S4ChampionNextMatchView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return S4ChampionNextMatchView_ui

