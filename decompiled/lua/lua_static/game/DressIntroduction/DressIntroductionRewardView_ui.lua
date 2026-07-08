----------------------------
-- Author: Elex
-- Date: 2018-03-28 Wednesday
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
local DressIntroductionRewardView_ui = class("DressIntroductionRewardView_ui")

--#ui propertys


--#function
function DressIntroductionRewardView_ui:create(owner, viewType)
	local ret = DressIntroductionRewardView_ui.new()
	CustomUtility:LoadUi("DressIntroductionRewardView.ccbi", ret, owner, true, viewType, viewSize, params)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function DressIntroductionRewardView_ui:initLang()
end

function DressIntroductionRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DressIntroductionRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DressIntroductionRewardView_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function DressIntroductionRewardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.DressIntroduction.DressIntroductionRewardCell", 1, 20, "DressIntroductionRewardCell")
end

function DressIntroductionRewardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return DressIntroductionRewardView_ui

