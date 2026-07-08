----------------------------
-- Author: Elex
-- Date: 2026-05-25 Monday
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
local DragonFireRewardRateView_ui = class("DragonFireRewardRateView_ui")

--#ui propertys


--#function
function DragonFireRewardRateView_ui:create(owner, viewType, paramTable)
	local ret = DragonFireRewardRateView_ui.new()
	CustomUtility:LoadUi("DragonFireRewardRateView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DragonFireRewardRateView_ui:initLang()
end

function DragonFireRewardRateView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonFireRewardRateView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DragonFireRewardRateView_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

function DragonFireRewardRateView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.anniversary11.DragonFire.DragonFireRewardRateCell", 1, 7, "DragonFireRewardRateCell")
end

function DragonFireRewardRateView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DragonFireRewardRateView_ui

