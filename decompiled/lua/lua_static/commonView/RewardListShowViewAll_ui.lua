----------------------------
-- Author: Elex
-- Date: 2019-11-20 Wednesday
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
local RewardListShowViewAll_ui = class("RewardListShowViewAll_ui")

--#ui propertys


--#function
function RewardListShowViewAll_ui:create(owner, viewType, paramTable)
	local ret = RewardListShowViewAll_ui.new()
	CustomUtility:LoadUi("RewardListShowViewAll.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function RewardListShowViewAll_ui:initLang()
end

function RewardListShowViewAll_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RewardListShowViewAll_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RewardListShowViewAll_ui:onInfoBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInfoBtnClick", pSender, event)
end

function RewardListShowViewAll_ui:onOkBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkBtnClick", pSender, event)
end

function RewardListShowViewAll_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView1", "game.activity.NewbeeCastle.NewbeeCastlePopupCell", 1, 5, "NewbeeCastlePopupCell")
	TableViewSmoker:createView(self, "m_pTableView2", "game.activity.NewbeeCastle.NewbeeCastlePopupCell", 1, 5, "NewbeeCastlePopupCell")
end

function RewardListShowViewAll_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RewardListShowViewAll_ui

