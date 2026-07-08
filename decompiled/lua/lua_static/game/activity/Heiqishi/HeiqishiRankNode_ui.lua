----------------------------
-- Author: Elex
-- Date: 2023-09-20 Wednesday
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
local HeiqishiRankNode_ui = class("HeiqishiRankNode_ui")

--#ui propertys


--#function
function HeiqishiRankNode_ui:create(owner, viewType, paramTable)
	local ret = HeiqishiRankNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("HeiqishiRankNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function HeiqishiRankNode_ui:initLang()
	LabelSmoker:setText(self.m_tNameLabel, "115825")
	LabelSmoker:setText(self.m_tPowerLabel, "140096")
	LabelSmoker:setText(self.m_tServerLabel, "102139")
	LabelSmoker:setText(self.m_tipsLabel, "221125")
end

function HeiqishiRankNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeiqishiRankNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeiqishiRankNode_ui:onClickPicBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn", pSender, event)
end

function HeiqishiRankNode_ui:onRewardButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButtonClick", pSender, event)
end

function HeiqishiRankNode_ui:onClickPicBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn", pSender, event)
end

function HeiqishiRankNode_ui:onRewardButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButtonClick", pSender, event)
end

function HeiqishiRankNode_ui:onClickPicBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn", pSender, event)
end

function HeiqishiRankNode_ui:onRewardButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButtonClick", pSender, event)
end

function HeiqishiRankNode_ui:onSwitchBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onSwitchBtnClick", pSender, event)
end

function HeiqishiRankNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableNode", "game.activity.Heiqishi.HeiqishiRankCell", 1, 8, "HeiqishiRankCell")
end

function HeiqishiRankNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return HeiqishiRankNode_ui

