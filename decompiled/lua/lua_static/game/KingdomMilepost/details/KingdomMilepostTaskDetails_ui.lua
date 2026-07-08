----------------------------
-- Author: Elex
-- Date: 2022-08-02 Tuesday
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
local KingdomMilepostTaskDetails_ui = class("KingdomMilepostTaskDetails_ui")

--#ui propertys


--#function
function KingdomMilepostTaskDetails_ui:create(owner, viewType, paramTable)
	local ret = KingdomMilepostTaskDetails_ui.new()
	CustomUtility:DoRes(5, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("KingdomMilepostTaskDetails.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function KingdomMilepostTaskDetails_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "683930")
	ButtonSmoker:setText(self.m_tab1, "52095504")
	ButtonSmoker:setText(self.m_tab2, "52095504")
end

function KingdomMilepostTaskDetails_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingdomMilepostTaskDetails_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingdomMilepostTaskDetails_ui:onGotoClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGotoClick", pSender, event)
end

function KingdomMilepostTaskDetails_ui:onClickPage1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage1", pSender, event)
end

function KingdomMilepostTaskDetails_ui:onClickPage2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPage2", pSender, event)
end

function KingdomMilepostTaskDetails_ui:onGetRewardClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetRewardClick", pSender, event)
end

function KingdomMilepostTaskDetails_ui:initTableView()
	TableViewSmoker:createView(self, "m_rewardRandTabView", "game.KingdomMilepost.details.KingdomMilepostTaskRewardRankCell", 1, 6, "KingdomMilepostTaskRewardRankCell")
	TableViewSmoker:createView(self, "m_rankTabview", "game.KingdomMilepost.details.KingdomMilepostTaskRankCell", 1, 5, "KingdomMilepostTaskRankCell")
end

function KingdomMilepostTaskDetails_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return KingdomMilepostTaskDetails_ui

