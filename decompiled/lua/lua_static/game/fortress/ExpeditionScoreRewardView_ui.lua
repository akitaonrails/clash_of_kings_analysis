----------------------------
-- Author: Elex
-- Date: 2020-07-23 Thursday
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
local ExpeditionScoreRewardView_ui = class("ExpeditionScoreRewardView_ui")

--#ui propertys


--#function
function ExpeditionScoreRewardView_ui:create(owner, viewType, paramTable)
	local ret = ExpeditionScoreRewardView_ui.new()
	CustomUtility:LoadUi("ExpeditionScoreRewardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function ExpeditionScoreRewardView_ui:initLang()
end

function ExpeditionScoreRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ExpeditionScoreRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ExpeditionScoreRewardView_ui:onClickGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGet", pSender, event)
end

function ExpeditionScoreRewardView_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

function ExpeditionScoreRewardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView1", "game.fortress.ExpeditionScoreExtraRewardCell", 1, 10, "ExpeditionScoreExtraRewardCell")
	TableViewSmoker:createView(self, "m_listTableView2", "game.equipment.EquipRank.EquipmentRewardCell", 1, 10, "EquipmentRewardCell")
end

function ExpeditionScoreRewardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return ExpeditionScoreRewardView_ui

