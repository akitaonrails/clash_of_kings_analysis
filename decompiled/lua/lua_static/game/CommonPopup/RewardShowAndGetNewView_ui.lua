----------------------------
-- Author: Elex
-- Date: 2025-04-09 Wednesday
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
local RewardShowAndGetNewView_ui = class("RewardShowAndGetNewView_ui")

--#ui propertys


--#function
function RewardShowAndGetNewView_ui:create(owner, viewType, paramTable)
	local ret = RewardShowAndGetNewView_ui.new()
	CustomUtility:DoRes(502, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("RewardShowAndGetNewView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function RewardShowAndGetNewView_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF26, "167548")
	LabelSmoker:setText(self.m_labelTitle, "103758")
end

function RewardShowAndGetNewView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RewardShowAndGetNewView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RewardShowAndGetNewView_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function RewardShowAndGetNewView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.CommonPopup.RewardShowAndGetNewCell", 1, 3, "RewardShowAndGetNewCell")
end

function RewardShowAndGetNewView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RewardShowAndGetNewView_ui

