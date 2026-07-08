----------------------------
-- Author: Elex
-- Date: 2022-10-26 Wednesday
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
local SW_MainView_ui = class("SW_MainView_ui")

--#ui propertys


--#function
function SW_MainView_ui:create(owner, viewType, paramTable)
	local ret = SW_MainView_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(514, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("SW_MainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function SW_MainView_ui:initLang()
	LabelSmoker:setText(self.m_labelAllDes, "80000022")
	LabelSmoker:setText(self.m_pLabelTTF78, "170927")
	LabelSmoker:setText(self.m_pLabelTTF79, "9200776")
	LabelSmoker:setText(self.m_lblTeamDes1, "80000248")
	LabelSmoker:setText(self.m_lblTeamDes2, "80000249")
	LabelSmoker:setText(self.m_lblTeamDes3, "140038")
	LabelSmoker:setText(self.m_lblTeamDes4, "80000240")
	LabelSmoker:setText(self.m_titleTxt, "9200774")
	ButtonSmoker:setText(self.m_btnTab2, "80000018")
	ButtonSmoker:setText(self.m_btnTab1, "80000019")
	ButtonSmoker:setText(self.m_btnTab3, "10300005")
	ButtonSmoker:setText(self.m_btnTab4, "80000020")
	ButtonSmoker:setText(self.m_btnAllTeam, "164228")
end

function SW_MainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SW_MainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SW_MainView_ui:onKvkRewardButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onKvkRewardButtonClick", pSender, event)
end

function SW_MainView_ui:onClickBtnTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTab", pSender, event)
end

function SW_MainView_ui:onClickBtnTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTab", pSender, event)
end

function SW_MainView_ui:onClickBtnTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTab", pSender, event)
end

function SW_MainView_ui:onClickBtnTab(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTab", pSender, event)
end

function SW_MainView_ui:onClickBtnTaskInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTaskInfo", pSender, event)
end

function SW_MainView_ui:onClickBtnBuffInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBuffInfo", pSender, event)
end

function SW_MainView_ui:onClickLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickLeft", pSender, event)
end

function SW_MainView_ui:onClickRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRight", pSender, event)
end

function SW_MainView_ui:bottomBlockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "bottomBlockClick", pSender, event)
end

function SW_MainView_ui:onClickBtnEnterBattle(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnEnterBattle", pSender, event)
end

function SW_MainView_ui:onClickBtnDonate(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDonate", pSender, event)
end

function SW_MainView_ui:onClickBtnTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTip", pSender, event)
end

function SW_MainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tvKingBuff", "game.seaWar.SW_KingTaskBuffCell", 0, 6, "SW_KingTaskBuffCell")
	TableViewSmoker:createView(self, "m_tvSubPhase", "game.seaWar.SW_SubPhaseNode", 0, 6, "SW_SubPhaseNode")
	TableViewSmoker:createView(self, "m_tvPersonalRank", "game.seaWar.SW_PersonalRankCell", 1, 10, "SW_PersonalRankCell")
	TableViewSmoker:createView(self, "m_tvKingdomRank", "game.seaWar.SW_KingdomRankCell", 1, 0, "SW_KingdomRankCell")
	TableViewSmoker:createView(self, "m_tvTeamRank", "game.seaWar.team.SeaWarTeamRankCell", 1, 0, "SeaWarTeamRankCell")
end

function SW_MainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SW_MainView_ui

