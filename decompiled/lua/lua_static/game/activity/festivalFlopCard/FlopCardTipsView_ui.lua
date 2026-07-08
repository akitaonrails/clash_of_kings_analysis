----------------------------
-- Author: Elex
-- Date: 2018-12-13 Thursday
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
local FlopCardTipsView_ui = class("FlopCardTipsView_ui")

--#ui propertys


--#function
function FlopCardTipsView_ui:create(owner, viewType, paramTable)
	local ret = FlopCardTipsView_ui.new()
	CustomUtility:LoadUi("FlopCardTipsView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FlopCardTipsView_ui:initLang()
end

function FlopCardTipsView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FlopCardTipsView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FlopCardTipsView_ui:onRewardBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardBtnClick", pSender, event)
end

function FlopCardTipsView_ui:onGaiLvBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGaiLvBtnClick", pSender, event)
end

function FlopCardTipsView_ui:onReward1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReward1Click", pSender, event)
end

function FlopCardTipsView_ui:onReward2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReward2Click", pSender, event)
end

function FlopCardTipsView_ui:onReward3Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onReward3Click", pSender, event)
end

function FlopCardTipsView_ui:initTableView()
	TableViewSmoker:createView(self, "m_infoList", "game.activity.festivalFlopCard.FlopCardTipsCell", 1, 6, "FlopCardTipsCell")
end

function FlopCardTipsView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FlopCardTipsView_ui

