----------------------------
-- Author: Elex
-- Date: 2019-05-09 Thursday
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
local RechargeLegendRankNode_ui = class("RechargeLegendRankNode_ui")

--#ui propertys


--#function
function RechargeLegendRankNode_ui:create(owner, viewType, paramTable)
	local ret = RechargeLegendRankNode_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(11, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("RechargeLegendRankNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function RechargeLegendRankNode_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF17, "221128")
end

function RechargeLegendRankNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RechargeLegendRankNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RechargeLegendRankNode_ui:onClickHelpBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHelpBtn", pSender, event)
end

function RechargeLegendRankNode_ui:onClickPicBtn1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn1", pSender, event)
end

function RechargeLegendRankNode_ui:onRewardButton1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButton1Click", pSender, event)
end

function RechargeLegendRankNode_ui:onClickPicBtn2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn2", pSender, event)
end

function RechargeLegendRankNode_ui:onRewardButton2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButton2Click", pSender, event)
end

function RechargeLegendRankNode_ui:onClickPicBtn3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn3", pSender, event)
end

function RechargeLegendRankNode_ui:onRewardButton3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButton3Click", pSender, event)
end

function RechargeLegendRankNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.RechargeLegend.RechargeLegendRankCell", 1, 10, "RechargeLegendRankCell")
end

function RechargeLegendRankNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RechargeLegendRankNode_ui

