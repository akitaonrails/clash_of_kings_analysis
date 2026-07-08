----------------------------
-- Author: Elex
-- Date: 2025-04-01 Tuesday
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
local NewGrowthFundView_ui = class("NewGrowthFundView_ui")

--#ui propertys


--#function
function NewGrowthFundView_ui:create(owner, viewType, paramTable)
	local ret = NewGrowthFundView_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("GrowthFundView_new.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function NewGrowthFundView_ui:initLang()
end

function NewGrowthFundView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NewGrowthFundView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NewGrowthFundView_ui:onClickBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn1", pSender, event)
end

function NewGrowthFundView_ui:onClickBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn2", pSender, event)
end

function NewGrowthFundView_ui:onClickBtn3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn3", pSender, event)
end

function NewGrowthFundView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

function NewGrowthFundView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function NewGrowthFundView_ui:onBuyButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButtonClick", pSender, event)
end

function NewGrowthFundView_ui:initTableView()
	TableViewSmoker:createView(self, "m_rewardViewList", "game.activity.NewbeeCastle.NewbeeCastleRewardCell", 2, 2, "NewbeeCastleRewardCell")
end

function NewGrowthFundView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return NewGrowthFundView_ui

