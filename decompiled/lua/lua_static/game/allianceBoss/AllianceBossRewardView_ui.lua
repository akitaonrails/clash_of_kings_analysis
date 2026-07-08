----------------------------
-- Author: Elex
-- Date: 2019-01-10 Thursday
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
local AllianceBossRewardView_ui = class("AllianceBossRewardView_ui")

--#ui propertys


--#function
function AllianceBossRewardView_ui:create(owner, viewType, paramTable)
	local ret = AllianceBossRewardView_ui.new()
	CustomUtility:LoadUi("AllianceBossRewardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function AllianceBossRewardView_ui:initLang()
	LabelSmoker:setText(self.m_titleLabel, "102139")
	ButtonSmoker:setText(self.m_atkBtn, "2910563")
	ButtonSmoker:setText(self.m_killBtn, "2910564")
end

function AllianceBossRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceBossRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceBossRewardView_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

function AllianceBossRewardView_ui:onAtkBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onAtkBtnClick", pSender, event)
end

function AllianceBossRewardView_ui:onKillBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onKillBtnClick", pSender, event)
end

function AllianceBossRewardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "game.allianceBoss.AllianceBossRewardCell", 1, 10, "AllianceBossRewardCell")
end

function AllianceBossRewardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return AllianceBossRewardView_ui

