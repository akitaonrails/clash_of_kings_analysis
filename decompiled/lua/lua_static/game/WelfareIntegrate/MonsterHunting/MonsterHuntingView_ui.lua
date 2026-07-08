----------------------------
-- Author: Elex
-- Date: 2025-08-04 Monday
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
local MonsterHuntingView_ui = class("MonsterHuntingView_ui")

--#ui propertys


--#function
function MonsterHuntingView_ui:create(owner, viewType, paramTable)
	local ret = MonsterHuntingView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("MonsterHuntingView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function MonsterHuntingView_ui:initLang()
	LabelSmoker:setText(self.m_rankTxt, "52095511")
	LabelSmoker:setText(self.m_sorceDesc, "133105")
end

function MonsterHuntingView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MonsterHuntingView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MonsterHuntingView_ui:onClickMethod(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickMethod", pSender, event)
end

function MonsterHuntingView_ui:onClickRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRank", pSender, event)
end

function MonsterHuntingView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function MonsterHuntingView_ui:initTableView()
	TableViewSmoker:createView(self, "m_contentTable", "game.WelfareIntegrate.MonsterHunting.MonsterHuntingCell", 1, 4, "MonsterHuntingCell")
end

function MonsterHuntingView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return MonsterHuntingView_ui

