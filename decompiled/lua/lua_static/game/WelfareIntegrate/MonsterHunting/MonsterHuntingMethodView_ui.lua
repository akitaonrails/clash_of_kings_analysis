----------------------------
-- Author: Elex
-- Date: 2025-07-24 Thursday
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
local MonsterHuntingMethodView_ui = class("MonsterHuntingMethodView_ui")

--#ui propertys


--#function
function MonsterHuntingMethodView_ui:create(owner, viewType, paramTable)
	local ret = MonsterHuntingMethodView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("MonsterHuntingMethodView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function MonsterHuntingMethodView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "53119820")
end

function MonsterHuntingMethodView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MonsterHuntingMethodView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MonsterHuntingMethodView_ui:onClickClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickClose", pSender, event)
end

function MonsterHuntingMethodView_ui:initTableView()
	TableViewSmoker:createView(self, "m_contentTable", "game.WelfareIntegrate.MonsterHunting.MonsterHuntingMethodCell", 1, 20, "MonsterHuntingMethodCell")
end

function MonsterHuntingMethodView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return MonsterHuntingMethodView_ui

