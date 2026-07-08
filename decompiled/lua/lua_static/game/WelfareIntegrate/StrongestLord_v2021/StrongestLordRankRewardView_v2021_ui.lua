----------------------------
-- Author: Elex
-- Date: 2021-06-24 Thursday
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
local StrongestLordRankRewardView_v2021_ui = class("StrongestLordRankRewardView_v2021_ui")

--#ui propertys


--#function
function StrongestLordRankRewardView_v2021_ui:create(owner, viewType, paramTable)
	local ret = StrongestLordRankRewardView_v2021_ui.new()
	CustomUtility:LoadUi("StrongestLordRankRewardView_v2021.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function StrongestLordRankRewardView_v2021_ui:initLang()
end

function StrongestLordRankRewardView_v2021_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StrongestLordRankRewardView_v2021_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function StrongestLordRankRewardView_v2021_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

function StrongestLordRankRewardView_v2021_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.WelfareIntegrate.StrongestLord_v2021.StrongestLordRankRewardCell_v2021", 1, 10, "StrongestLordRankRewardCell_v2021")
end

function StrongestLordRankRewardView_v2021_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return StrongestLordRankRewardView_v2021_ui

