----------------------------
-- Author: Elex
-- Date: 2021-06-17 Thursday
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
local EpochInfoView_ui = class("EpochInfoView_ui")

--#ui propertys


--#function
function EpochInfoView_ui:create(owner, viewType, paramTable)
	local ret = EpochInfoView_ui.new()
	CustomUtility:LoadUi("EpochInfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function EpochInfoView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "52145660")
	LabelSmoker:setText(self.m_pLabelTTF11, "9711905")
	LabelSmoker:setText(self.m_rewardLabel, "52145651")
	LabelSmoker:setText(self.m_rightsLabel, "52145652")
	ButtonSmoker:setText(self.m_getButton, "101313")
end

function EpochInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EpochInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EpochInfoView_ui:onLeftButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeftButtonClick", pSender, event)
end

function EpochInfoView_ui:onRightButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRightButtonClick", pSender, event)
end

function EpochInfoView_ui:onClickGetButton(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGetButton", pSender, event)
end

function EpochInfoView_ui:initTableView()
	TableViewSmoker:createView(self, "m_rightsTableView", "game.Epoch.EpochRightsCell", 0, 4, "EpochRightsCell")
	TableViewSmoker:createView(self, "m_rewardTableView", "game.Epoch.EpochRewardCell", 0, 5, "EpochRewardCell")
end

function EpochInfoView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return EpochInfoView_ui

