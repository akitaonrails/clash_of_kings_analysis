----------------------------
-- Author: Elex
-- Date: 2021-01-14 Thursday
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
local EquipmentRewardView_ui = class("EquipmentRewardView_ui")

--#ui propertys


--#function
function EquipmentRewardView_ui:create(owner, viewType, paramTable)
	local ret = EquipmentRewardView_ui.new()
	CustomUtility:LoadUi("EquipmentRewardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function EquipmentRewardView_ui:initLang()
	ButtonSmoker:setText(self.m_btnReward, "107516")
end

function EquipmentRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function EquipmentRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function EquipmentRewardView_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

function EquipmentRewardView_ui:onClickReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReward", pSender, event)
end

function EquipmentRewardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.equipment.EquipRank.EquipmentRewardCell", 1, 10, "EquipmentRewardCell")
end

function EquipmentRewardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return EquipmentRewardView_ui

