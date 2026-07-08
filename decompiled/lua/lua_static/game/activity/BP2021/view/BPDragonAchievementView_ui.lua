----------------------------
-- Author: Elex
-- Date: 2022-05-31 Tuesday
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
local BPDragonAchievementView_ui = class("BPDragonAchievementView_ui")

--#ui propertys


--#function
function BPDragonAchievementView_ui:create(owner, viewType, paramTable)
	local ret = BPDragonAchievementView_ui.new()
	CustomUtility:LoadUi("BPDragonAchievementView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function BPDragonAchievementView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "624948")
end

function BPDragonAchievementView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function BPDragonAchievementView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function BPDragonAchievementView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function BPDragonAchievementView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.activity.BP2021.view.BPDragonAchievementCell", 1, 5, "BPDragonAchievementCell")
end

function BPDragonAchievementView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return BPDragonAchievementView_ui

