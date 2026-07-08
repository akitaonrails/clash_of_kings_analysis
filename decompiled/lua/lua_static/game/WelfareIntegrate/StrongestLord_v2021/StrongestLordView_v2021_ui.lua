----------------------------
-- Author: Elex
-- Date: 2021-07-30 Friday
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
local StrongestLordView_v2021_ui = class("StrongestLordView_v2021_ui")

--#ui propertys


--#function
function StrongestLordView_v2021_ui:create(owner, viewType, paramTable)
	local ret = StrongestLordView_v2021_ui.new()
	CustomUtility:LoadUi("StrongestLordView_v2021.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function StrongestLordView_v2021_ui:initLang()
	LabelSmoker:setText(self.m_primaryTitle, "194005")
	LabelSmoker:setText(self.m_advancedTitle, "194007")
	ButtonSmoker:setText(self.m_primaryBtn, "194005")
	ButtonSmoker:setText(self.m_advancedBtn, "194007")
end

function StrongestLordView_v2021_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StrongestLordView_v2021_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function StrongestLordView_v2021_ui:onClickPrimary(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPrimary", pSender, event)
end

function StrongestLordView_v2021_ui:onClickAdvanced(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAdvanced", pSender, event)
end

function StrongestLordView_v2021_ui:onClickPrimaryRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPrimaryRank", pSender, event)
end

function StrongestLordView_v2021_ui:onClickAdvancedRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAdvancedRank", pSender, event)
end

function StrongestLordView_v2021_ui:onGetReward1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetReward1", pSender, event)
end

function StrongestLordView_v2021_ui:onGetReward2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetReward2", pSender, event)
end

function StrongestLordView_v2021_ui:onGetReward3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetReward3", pSender, event)
end

function StrongestLordView_v2021_ui:onGetPrepareReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGetPrepareReward", pSender, event)
end

function StrongestLordView_v2021_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.WelfareIntegrate.StrongestLord_v2021.StrongestLordCell_v2021", 1, 4, "StrongestLordCell_v2021")
end

function StrongestLordView_v2021_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return StrongestLordView_v2021_ui

