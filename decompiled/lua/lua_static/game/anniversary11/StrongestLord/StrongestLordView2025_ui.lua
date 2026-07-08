----------------------------
-- Author: Elex
-- Date: 2026-03-11 Wednesday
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
local StrongestLordView2025_ui = class("StrongestLordView2025_ui")

--#ui propertys


--#function
function StrongestLordView2025_ui:create(owner, viewType, paramTable)
	local ret = StrongestLordView2025_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("StrongestLordView2025.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function StrongestLordView2025_ui:initLang()
	LabelSmoker:setText(self.m_pLabelTTF136, "52792908")
end

function StrongestLordView2025_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StrongestLordView2025_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function StrongestLordView2025_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function StrongestLordView2025_ui:onLeftClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLeftClick", pSender, event)
end

function StrongestLordView2025_ui:onRightClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRightClick", pSender, event)
end

function StrongestLordView2025_ui:onClickBoxReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBoxReward", pSender, event)
end

function StrongestLordView2025_ui:onClickBoxReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBoxReward", pSender, event)
end

function StrongestLordView2025_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.anniversary11.StrongestLord.StrongestLordBonusPointCell", 1, 10, "StrongestLordBonusPointCell")
end

function StrongestLordView2025_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return StrongestLordView2025_ui

