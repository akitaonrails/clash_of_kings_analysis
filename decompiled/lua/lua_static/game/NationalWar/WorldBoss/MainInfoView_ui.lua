----------------------------
-- Author: Elex
-- Date: 2019-12-05 Thursday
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
local MainInfoView_ui = class("MainInfoView_ui")

--#ui propertys


--#function
function MainInfoView_ui:create(owner, viewType, paramTable)
	local ret = MainInfoView_ui.new()
	CustomUtility:DoRes(506, true)
	CustomUtility:DoRes(520, true)
	CustomUtility:LoadUi("WorldBossMainInfoView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function MainInfoView_ui:initLang()
	LabelSmoker:setText(self.m_lblAngerTitle, "623040")
	LabelSmoker:setText(self.m_lblAngerDes, "623043")
end

function MainInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MainInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function MainInfoView_ui:onClickTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickTip", pSender, event)
end

function MainInfoView_ui:onClickReward(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReward", pSender, event)
end

function MainInfoView_ui:onClickAttack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickAttack", pSender, event)
end

function MainInfoView_ui:onClickReward1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickReward1", pSender, event)
end

function MainInfoView_ui:onBtnInfo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnInfo", pSender, event)
end

function MainInfoView_ui:initTableView()
	TableViewSmoker:createView(self, "m_rankListView", "game.NationalWar.WorldBoss.MainInfoCell", 1, 2, "WorldBossMainInfoCell")
end

function MainInfoView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return MainInfoView_ui

