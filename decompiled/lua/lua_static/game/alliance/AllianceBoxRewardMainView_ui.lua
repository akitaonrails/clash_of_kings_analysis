----------------------------
-- Author: Elex
-- Date: 2026-04-16 Thursday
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
local AllianceBoxRewardMainView_ui = class("AllianceBoxRewardMainView_ui")

--#ui propertys


--#function
function AllianceBoxRewardMainView_ui:create(owner, viewType, paramTable)
	local ret = AllianceBoxRewardMainView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("AllianceBoxRewardMainView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AllianceBoxRewardMainView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "52666506")
end

function AllianceBoxRewardMainView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceBoxRewardMainView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceBoxRewardMainView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function AllianceBoxRewardMainView_ui:onBtnSelectClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnSelectClick", pSender, event)
end

function AllianceBoxRewardMainView_ui:onBtnTab1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnTab1Click", pSender, event)
end

function AllianceBoxRewardMainView_ui:onBtnTab2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnTab2Click", pSender, event)
end

function AllianceBoxRewardMainView_ui:onBtnCollectClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnCollectClick", pSender, event)
end

function AllianceBoxRewardMainView_ui:onBtnDeleteAllClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnDeleteAllClick", pSender, event)
end

function AllianceBoxRewardMainView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.alliance.AllianceBoxRewardCell", 1, 3, "AllianceBoxRewardCell")
end

function AllianceBoxRewardMainView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AllianceBoxRewardMainView_ui

