----------------------------
-- Author: Elex
-- Date: 2020-04-20 Monday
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
local StrongestLordRankRewardView_ui = class("StrongestLordRankRewardView_ui")

--#ui propertys


--#function
function StrongestLordRankRewardView_ui:create(owner, viewType, paramTable)
	local ret = StrongestLordRankRewardView_ui.new()
	CustomUtility:LoadUi("StrongestLordRankRewardView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function StrongestLordRankRewardView_ui:initLang()
end

function StrongestLordRankRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StrongestLordRankRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function StrongestLordRankRewardView_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

function StrongestLordRankRewardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.WelfareIntegrate.StrongestLord.StrongestLordRankRewardCell", 1, 10, "StrongestLordRankRewardCell")
end

function StrongestLordRankRewardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return StrongestLordRankRewardView_ui

