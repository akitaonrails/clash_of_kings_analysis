----------------------------
-- Author: Elex
-- Date: 2019-03-25 Monday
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
local FestivalActivitiesLuckyDogsNode_v2_ui = class("FestivalActivitiesLuckyDogsNode_v2_ui")

--#ui propertys


--#function
function FestivalActivitiesLuckyDogsNode_v2_ui:create(owner, viewType, paramTable)
	local ret = FestivalActivitiesLuckyDogsNode_v2_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FestivalActivitiesLuckyDogsNode_v2.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActivitiesLuckyDogsNode_v2_ui:initLang()
	LabelSmoker:setText(self.m_labelName, "140351")
	LabelSmoker:setText(self.m_labelKingdom, "165845")
	LabelSmoker:setText(self.m_labeTurnNum, "500118")
	ButtonSmoker:setText(self.m_obtainBtn, "114045")
	ButtonSmoker:setText(self.m_btnWinningList, "500119")
end

function FestivalActivitiesLuckyDogsNode_v2_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActivitiesLuckyDogsNode_v2_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActivitiesLuckyDogsNode_v2_ui:onClickDesc(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDesc", pSender, event)
end

function FestivalActivitiesLuckyDogsNode_v2_ui:onClickDonationCount(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDonationCount", pSender, event)
end

function FestivalActivitiesLuckyDogsNode_v2_ui:onClickObtain(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickObtain", pSender, event)
end

function FestivalActivitiesLuckyDogsNode_v2_ui:onClickWinningList(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickWinningList", pSender, event)
end

function FestivalActivitiesLuckyDogsNode_v2_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 6, "FestivalActivitiesRewardCell")
	TableViewSmoker:createView(self, "m_luckyDogsTbl", "game.FestivalActivities.FestivalActivitiesLuckyDogCell", 1, 6, "FestivalActivitiesLuckyDogCell")
end

function FestivalActivitiesLuckyDogsNode_v2_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActivitiesLuckyDogsNode_v2_ui

