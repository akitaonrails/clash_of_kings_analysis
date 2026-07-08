----------------------------
-- Author: Elex
-- Date: 2018-08-27 Monday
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
local ConsumeActivityViewEx_ui = class("ConsumeActivityViewEx_ui")

--#ui propertys


--#function
function ConsumeActivityViewEx_ui:create(owner, viewType, paramTable)
	local ret = ConsumeActivityViewEx_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("ConsumeActivityViewEx.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ConsumeActivityViewEx_ui:initLang()
end

function ConsumeActivityViewEx_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ConsumeActivityViewEx_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ConsumeActivityViewEx_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function ConsumeActivityViewEx_ui:onClickRankList(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRankList", pSender, event)
end

function ConsumeActivityViewEx_ui:onHelpBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onHelpBtnClick", pSender, event)
end

function ConsumeActivityViewEx_ui:initTableView()
	TableViewSmoker:createView(self, "m_stepList", "game.activity.consumePointEx.ConsumeActivityPointCellEx", 0, 10, "ConsumeActivityPointCellEx")
	TableViewSmoker:createView(self, "m_rewardListNode", "game.activity.consumePointEx.ConsumeActivityRewardCellEx", 1, 10, "ConsumeActivityRewardCellEx")
end

function ConsumeActivityViewEx_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ConsumeActivityViewEx_ui

