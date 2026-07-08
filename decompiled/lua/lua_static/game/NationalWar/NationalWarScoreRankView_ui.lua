----------------------------
-- Author: Elex
-- Date: 2019-12-03 Tuesday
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
local NationalWarScoreRankView_ui = class("NationalWarScoreRankView_ui")

--#ui propertys


--#function
function NationalWarScoreRankView_ui:create(owner, viewType, paramTable)
	local ret = NationalWarScoreRankView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("NationalWarScoreRankView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function NationalWarScoreRankView_ui:initLang()
	LabelSmoker:setText(self.m_totalPoints, "170901")
end

function NationalWarScoreRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NationalWarScoreRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NationalWarScoreRankView_ui:onClickPicBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn1", pSender, event)
end

function NationalWarScoreRankView_ui:onRewardButton1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButton1Click", pSender, event)
end

function NationalWarScoreRankView_ui:onClickPicBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn2", pSender, event)
end

function NationalWarScoreRankView_ui:onRewardButton2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButton2Click", pSender, event)
end

function NationalWarScoreRankView_ui:onClickPicBtn3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn3", pSender, event)
end

function NationalWarScoreRankView_ui:onRewardButton3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButton3Click", pSender, event)
end

function NationalWarScoreRankView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.NationalWar.NationalWarScoreRankCell", 1, 10, "NationalWarScoreRankCell")
end

function NationalWarScoreRankView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NationalWarScoreRankView_ui

