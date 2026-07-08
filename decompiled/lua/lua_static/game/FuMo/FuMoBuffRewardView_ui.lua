----------------------------
-- Author: Elex
-- Date: 2018-08-03 Friday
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
local FuMoBuffRewardView_ui = class("FuMoBuffRewardView_ui")

--#ui propertys


--#function
function FuMoBuffRewardView_ui:create(owner, viewType, paramTable)
	local ret = FuMoBuffRewardView_ui.new()
	CustomUtility:LoadUi("FuMoBuffRewardView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FuMoBuffRewardView_ui:initLang()
end

function FuMoBuffRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FuMoBuffRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FuMoBuffRewardView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function FuMoBuffRewardView_ui:onIntroButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onIntroButtonClick", pSender, event)
end

function FuMoBuffRewardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FuMo.FuMoBuffRewardCell", 1, 20, "FuMoBuffRewardCell")
end

function FuMoBuffRewardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FuMoBuffRewardView_ui

