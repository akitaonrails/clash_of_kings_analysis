----------------------------
-- Author: Elex
-- Date: 2019-06-04 Tuesday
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
local RewardListShowView_ui = class("RewardListShowView_ui")

--#ui propertys


--#function
function RewardListShowView_ui:create(owner, viewType, paramTable)
	local ret = RewardListShowView_ui.new()
	CustomUtility:LoadUi("RewardListShowView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function RewardListShowView_ui:initLang()
end

function RewardListShowView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RewardListShowView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RewardListShowView_ui:onOkBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onOkBtnClick", pSender, event)
end

function RewardListShowView_ui:onInfoBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onInfoBtnClick", pSender, event)
end

function RewardListShowView_ui:initTableView()
	TableViewSmoker:createView(self, "m_pTableView1", "game.activity.NewbeeCastle.NewbeeCastlePopupCell", 1, 5, "NewbeeCastlePopupCell")
end

function RewardListShowView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RewardListShowView_ui

