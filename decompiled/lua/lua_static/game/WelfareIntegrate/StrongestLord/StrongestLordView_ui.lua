----------------------------
-- Author: Elex
-- Date: 2020-04-24 Friday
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
local StrongestLordView_ui = class("StrongestLordView_ui")

--#ui propertys


--#function
function StrongestLordView_ui:create(owner, viewType, paramTable)
	local ret = StrongestLordView_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(6, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("StrongestLordView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function StrongestLordView_ui:initLang()
	LabelSmoker:setText(self.m_sorceTxt, "105815")
	MarqueeSmoker:setText(self.m_pMarquee8, "5603109")
end

function StrongestLordView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StrongestLordView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function StrongestLordView_ui:onClickBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnInfo", pSender, event)
end

function StrongestLordView_ui:onClickBtnDesc(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnDesc", pSender, event)
end

function StrongestLordView_ui:onBtnTaskClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnTaskClick", pSender, event)
end

function StrongestLordView_ui:onBtnPhraseRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnPhraseRankClick", pSender, event)
end

function StrongestLordView_ui:onBtnTotalRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnTotalRankClick", pSender, event)
end

function StrongestLordView_ui:onRewardPreviewClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardPreviewClick", pSender, event)
end

function StrongestLordView_ui:onHistoryRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHistoryRankClick", pSender, event)
end

function StrongestLordView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableview", "game.WelfareIntegrate.StrongestLord.StrongestLordRewardCell", 1, 4, "StrongestLordRewardCell")
end

function StrongestLordView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return StrongestLordView_ui

