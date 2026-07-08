----------------------------
-- Author: Elex
-- Date: 2018-06-05 Tuesday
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
local LordUpView_ui = class("LordUpView_ui")

--#ui propertys


--#function
function LordUpView_ui:create(owner, viewType)
	local ret = LordUpView_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("LordUpgradePlanView.ccbi", ret, owner, true, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function LordUpView_ui:initLang()
end

function LordUpView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LordUpView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function LordUpView_ui:onClickTab1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab1", pSender, event)
end

function LordUpView_ui:onClickTab2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab2", pSender, event)
end

function LordUpView_ui:onClickTab3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTab3", pSender, event)
end

function LordUpView_ui:onRankButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRankButtonClick", pSender, event)
end

function LordUpView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.activity.week.LordUpCell", 1, 3, "LordUpgradePlanCell")
end

function LordUpView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return LordUpView_ui

