----------------------------
-- Author: Elex
-- Date: 2025-02-11 Tuesday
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
local BattlePassRewardShow_ui = class("BattlePassRewardShow_ui")

--#ui propertys


--#function
function BattlePassRewardShow_ui:create(owner, viewType, paramTable)
	local ret = BattlePassRewardShow_ui.new()
	CustomUtility:DoRes(502, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("BattlePassRewardShow.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function BattlePassRewardShow_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF26_2, "670829")
	LabelSmoker:setText(self.m_pLabelTTF26_1, "670828")
	LabelSmoker:setText(self.m_pLabelTTF26, "167548")
	LabelSmoker:setText(self.m_pLabelTTF26_4, "108714")
	LabelSmoker:setText(self.m_pLabelTTF26_3, "52512416")
	LabelSmoker:setText(self.m_labelTitle, "103758")
end

function BattlePassRewardShow_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BattlePassRewardShow_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BattlePassRewardShow_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function BattlePassRewardShow_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.CommonPopup.RewardShowAndGetNewCell", 1, 2, "RewardShowAndGetNewCell")
	TableViewSmoker:createView(self, "m_tableView_1", "game.CommonPopup.RewardShowAndGetNewCell", 1, 2, "RewardShowAndGetNewCell")
end

function BattlePassRewardShow_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return BattlePassRewardShow_ui

