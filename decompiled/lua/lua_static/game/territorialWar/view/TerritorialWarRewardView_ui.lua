----------------------------
-- Author: Elex
-- Date: 2023-01-11 Wednesday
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
local TerritorialWarRewardView_ui = class("TerritorialWarRewardView_ui")

--#ui propertys


--#function
function TerritorialWarRewardView_ui:create(owner, viewType, paramTable)
	local ret = TerritorialWarRewardView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TerritorialWarRewardView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function TerritorialWarRewardView_ui:initLang()
end

function TerritorialWarRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TerritorialWarRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function TerritorialWarRewardView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function TerritorialWarRewardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_rewardList", "game.territorialWar.view.TerritorialWarRewardCell", 1, 5, "TerritorialWarRewardCell")
end

function TerritorialWarRewardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return TerritorialWarRewardView_ui

