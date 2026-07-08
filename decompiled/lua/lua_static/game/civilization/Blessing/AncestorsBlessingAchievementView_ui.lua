----------------------------
-- Author: Elex
-- Date: 2020-07-21 Tuesday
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
local AncestorsBlessingAchievementView_ui = class("AncestorsBlessingAchievementView_ui")

--#ui propertys


--#function
function AncestorsBlessingAchievementView_ui:create(owner, viewType, paramTable)
	local ret = AncestorsBlessingAchievementView_ui.new()
	CustomUtility:LoadUi("AncestorsBlessingAchievementView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AncestorsBlessingAchievementView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "624948")
end

function AncestorsBlessingAchievementView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AncestorsBlessingAchievementView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AncestorsBlessingAchievementView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function AncestorsBlessingAchievementView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.civilization.Blessing.AncestorsBlessingAchievementCell", 1, 5, "AncestorsBlessingAchievementCell")
end

function AncestorsBlessingAchievementView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AncestorsBlessingAchievementView_ui

